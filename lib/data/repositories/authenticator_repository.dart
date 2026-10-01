import 'dart:async';

import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/totp_service.dart';
import 'package:auth_app/domain/models/auth_account.dart';
import 'package:auth_app/domain/models/auth_code.dart';

class AuthenticatorRepository {
  AuthenticatorRepository({required this.store, required this.totpService});
  final SecureAccountStore store;
  final TotpService totpService;
  Future<void> _mutationQueue = Future<void>.value();
  Future<List<AuthAccount>> loadAccounts() async => (await store.read())
      .where((account) => account.deletedAt == null)
      .toList();
  Future<List<AuthAccount>> loadTrashedAccounts() async => (await store.read())
      .where((account) => account.deletedAt != null)
      .toList();
  Future<void> saveAccounts(List<AuthAccount> accounts) =>
      store.write(accounts);
  AuthAccount accountFromUri(String uri) => totpService.parseUri(uri);
  AuthCode codeFor(AuthAccount account, DateTime now) => AuthCode(
    account: account,
    code: totpService.generate(account, now),
    nextCode: totpService.generate(
      account,
      now.add(Duration(seconds: account.period)),
    ),
  );

  Future<void> addFromUri(String uri) => _serializeMutation(() async {
    final accounts = await store.read();
    final account = accountFromUri(uri);
    if (accounts.any(
      (item) => item.issuer == account.issuer && item.label == account.label,
    )) {
      throw const FormatException(
        'That account already exists, including in Trash.',
      );
    }
    await saveAccounts([...accounts, account]);
  });

  Future<void> addManual({
    required String issuer,
    required String label,
    required String secret,
  }) => addFromUri(
    Uri(
      scheme: 'otpauth',
      host: 'totp',
      path: '$issuer:$label',
      queryParameters: {'secret': secret, 'issuer': issuer},
    ).toString(),
  );

  Future<void> remove(String id) => _serializeMutation(() async {
    final accounts = await store.read();
    await saveAccounts(
      accounts
          .map(
            (account) => account.id == id
                ? account.copyWith(deletedAt: DateTime.now())
                : account,
          )
          .toList(growable: false),
    );
  });

  Future<void> restore(String id) => _serializeMutation(() async {
    final accounts = await store.read();
    await saveAccounts(
      accounts
          .map(
            (account) =>
                account.id == id ? account.copyWith(deletedAt: null) : account,
          )
          .toList(growable: false),
    );
  });

  Future<void> permanentlyDelete(String id) => _serializeMutation(() async {
    final accounts = await store.read();
    await saveAccounts(
      accounts.where((account) => account.id != id).toList(growable: false),
    );
  });

  Future<T> _serializeMutation<T>(Future<T> Function() operation) {
    final completer = Completer<T>();
    _mutationQueue = _mutationQueue.then((_) async {
      try {
        completer.complete(await operation());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}
