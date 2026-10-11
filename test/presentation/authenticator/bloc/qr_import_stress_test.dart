import 'dart:io';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_payload_database.dart';
import 'package:auth_app/data/services/account_payload_storage.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';

import '../../../support/qr_stress_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('100 distinct QR imports survive errors, encryption and database reopen', () async {
    final temp = await Directory.systemTemp.createTemp('tokn-qr-stress-');
    addTearDown(() => temp.delete(recursive: true));
    final path = File('${temp.path}/accounts.sqlite');
    var database = AccountPayloadDatabase(NativeDatabase(path));
    addTearDown(() => database.close());
    final legacy = stressStorage({});
    final keys = stressStorage({});
    final guard = AccountAccessGuard()..unlock();
    final tracker = NativeInteractionTracker();
    addTearDown(tracker.dispose);
    AccountVaultCipher cipher() => AccountVaultCipher(
      nativeInteractionTracker: tracker,
      deviceStorage: keys,
      protectedStorage: keys,
    );
    SecureAccountStore store() => SecureAccountStore(
      guard,
      payloadStorage: DriftAccountPayloadStorage(
        legacy: legacy,
        database: database,
      ),
      vaultCipher: cipher(),
    );
    var vault = store();
    await vault.setVaultPassword('Stress123!');
    final repository = AuthenticatorRepository(store: vault);
    final bloc = AuthenticatorMutationBloc(repository);
    addTearDown(bloc.close);
    final stopwatch = Stopwatch()..start();
    Future<AuthenticatorMutationState> event(
      AuthenticatorMutationEvent event,
      bool Function(AuthenticatorMutationState) predicate,
    ) {
      final result = bloc.stream
          .firstWhere(predicate)
          .timeout(const Duration(seconds: 10));
      bloc.add(event);
      return result;
    }

    for (var index = 0; index < 100; index++) {
      if (index % 20 == 0) {
        await event(
          const AuthenticatorMutationEvent.previewEnrollment(
            'https://example.test/not-an-otp',
          ),
          (s) => s.status == AuthenticatorMutationStatus.failure,
        );
      }
      await event(
        AuthenticatorMutationEvent.previewEnrollment(stressQrUri(index)),
        (s) => s.preview != null,
      );
      final saved = await event(
        const AuthenticatorMutationEvent.confirmPreview(),
        (s) =>
            s.status == AuthenticatorMutationStatus.success ||
            s.status == AuthenticatorMutationStatus.failure,
      );
      expect(
        saved.status,
        AuthenticatorMutationStatus.success,
        reason: 'QR account ${index + 1}: ${saved.message}',
      );
      if ([20, 40, 100].contains(index + 1)) {
        final accounts = await repository.loadAccounts();
        expect(accounts, hasLength(index + 1));
        expect(accounts.map((a) => a.secret).toSet(), hasLength(index + 1));
        final codes = accounts
            .map((a) => repository.codeFor(a, DateTime.utc(2026, 10, 11)))
            .toList();
        expect(codes, hasLength(index + 1));
        debugPrint(
          '${index + 1} different QR accounts imported in ${stopwatch.elapsedMilliseconds}ms',
        );
        await event(
          AuthenticatorMutationEvent.previewEnrollment(stressQrUri(index)),
          (s) => s.preview != null,
        );
        final duplicate = await event(
          const AuthenticatorMutationEvent.confirmPreview(),
          (s) => s.status == AuthenticatorMutationStatus.failure,
        );
        expect(duplicate.message, contains('already exists'));
        expect(await repository.loadAccounts(), hasLength(index + 1));
      }
    }
    final accounts = await repository.loadAccounts();
    final rows = await database.select(database.encryptedVaultRecords).get();
    expect(
      rows.where(
        (row) =>
            row.key.startsWith(DriftAccountPayloadStorage.accountRowPrefix),
      ),
      hasLength(100),
    );
    final payload = rows
        .singleWhere((r) => r.key == DriftAccountPayloadStorage.accountsKey)
        .value;
    expect(payload, startsWith(AccountVaultCipher.prefix));
    for (final account in accounts) {
      expect(payload, isNot(contains(account.secret)));
      expect(payload, isNot(contains(account.label)));
    }
    guard.lock();
    await database.close();
    database = AccountPayloadDatabase(NativeDatabase(path));
    vault = store();
    await vault.prepareUnlock(password: 'Stress123!');
    guard.unlock();
    await vault.finishPasswordUnlock(vault.accessEpoch);
    final restored = await AuthenticatorRepository(store: vault).loadAccounts();
    expect(
      restored.map((a) => a.toJson()).toList(),
      accounts.map((a) => a.toJson()).toList(),
    );
  });
}
