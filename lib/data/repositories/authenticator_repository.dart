import 'package:auth_app/domain/models/auth_account.dart';
import 'package:auth_app/domain/models/auth_code.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/totp_service.dart';

class AuthenticatorRepository {
  AuthenticatorRepository({required this.store, required this.totpService});
  final SecureAccountStore store;
  final TotpService totpService;
  Future<List<AuthAccount>> loadAccounts() => store.read();
  Future<void> saveAccounts(List<AuthAccount> accounts) =>
      store.write(accounts);
  AuthAccount accountFromUri(String uri) => totpService.parseUri(uri);
  AuthCode codeFor(AuthAccount account, DateTime now) =>
      AuthCode(account: account, code: totpService.generate(account, now));

  Future<void> addFromUri(String uri) async {
    final accounts = await loadAccounts();
    final account = accountFromUri(uri);
    if (accounts.any(
      (item) => item.issuer == account.issuer && item.label == account.label,
    )) {
      throw const FormatException('That account already exists.');
    }
    await saveAccounts([...accounts, account]);
  }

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

  Future<void> remove(String id) async {
    final accounts = await loadAccounts();
    await saveAccounts(
      accounts.where((account) => account.id != id).toList(growable: false),
    );
  }
}
