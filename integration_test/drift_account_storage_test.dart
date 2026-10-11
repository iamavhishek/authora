import 'dart:convert';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_payload_database.dart';
import 'package:auth_app/data/services/account_payload_storage.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

FlutterSecureStorage memoryStorage(Map<String, String> values) {
  final storage = _Storage();
  when(() => storage.read(key: any(named: 'key')))
      .thenAnswer((call) async => values[call.namedArguments[#key]]);
  when(
    () => storage.write(
      key: any(named: 'key'),
      value: any(named: 'value'),
    ),
  ).thenAnswer((call) async {
    values[call.namedArguments[#key] as String] =
        call.namedArguments[#value] as String;
  });
  when(() => storage.delete(key: any(named: 'key'))).thenAnswer((call) async {
    values.remove(call.namedArguments[#key]);
  });
  return storage;
}

class _Database extends AccountPayloadDatabase {
  _Database() : super(driftDatabase(name: 'tokn_accounts_integration'));
  int reads = 0;
  @override
  Future<String?> readValue(String key) {
    reads++;
    return super.readValue(key);
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'encrypted Drift vault migrates, gates access and survives database reopen',
    (tester) async {
      final legacyData = <String, String>{
        DriftAccountPayloadStorage.accountsKey: jsonEncode([
          {
            'id': 'account',
            'issuer': 'Example',
            'label': 'user',
            'secret': 'JBSWY3DPEHPK3PXP',
            'algorithm': 'SHA1',
            'digits': 6,
            'period': 30,
          },
        ]),
      };
      final keys = memoryStorage({});
      final legacy = memoryStorage(legacyData);
      final guard = AccountAccessGuard()..unlock();
      final tracker = NativeInteractionTracker();
      addTearDown(tracker.dispose);
      AccountVaultCipher cipher() => AccountVaultCipher(
        nativeInteractionTracker: tracker,
        protectedStorage: keys,
        deviceStorage: keys,
      );
      final oldStore = SecureAccountStore(
        guard,
        storage: legacy,
        vaultCipher: cipher(),
      );
      await oldStore.setVaultPassword('Vault123!');
      final ciphertext = legacyData[DriftAccountPayloadStorage.accountsKey]!;
      final settings = <String, String>{'tokn.vault_password.v1': 'Vault123!'};
      final secureSettings = memoryStorage(settings);
      var database = _Database();
      addTearDown(() => database.close());
      await database.delete(database.encryptedVaultRecords).go();
      database.reads = 0;
      var store = SecureAccountStore(
        guard,
        payloadStorage: DriftAccountPayloadStorage(
          legacy: legacy,
          database: database,
        ),
        vaultCipher: cipher(),
      );
      var security = SecurityService(
        storage: secureSettings,
        accountStore: store,
        nativeInteractionTracker: tracker,
      );
      await security.setAppPin('174829');
      security.setPinAuthentication(() async => false);
      guard.lock();
      expect(await security.unlockAccounts(), isFalse);
      expect(database.reads, 0);
      expect(legacyData[DriftAccountPayloadStorage.accountsKey], ciphertext);
      security.setPinAuthentication(
        () async => (await security.verifyAppPin('174829')).verified,
      );
      expect(await security.unlockAccounts(), isTrue);
      await security.finalizeAccountUnlock();
      expect(
        await database.readValue(DriftAccountPayloadStorage.accountsKey),
        ciphertext,
      );
      expect(
        legacyData.containsKey(DriftAccountPayloadStorage.accountsKey),
        isFalse,
      );
      final account = (await store.read()).single;
      expect(account.secret, 'JBSWY3DPEHPK3PXP');
      await store.write([
        account.copyWith(notes: 'private note', tags: ['Personal']),
      ]);
      final rows = await database.select(database.encryptedVaultRecords).get();
      for (final row in rows) {
        expect(row.value, isNot(contains(account.secret)));
        expect(row.value, isNot(contains('private note')));
        expect(row.value, isNot(contains('Personal')));
      }
      guard.lock();
      await database.close();
      database = _Database();
      store = SecureAccountStore(
        guard,
        payloadStorage: DriftAccountPayloadStorage(
          legacy: legacy,
          database: database,
        ),
        vaultCipher: cipher(),
      );
      security = SecurityService(
        storage: secureSettings,
        accountStore: store,
        nativeInteractionTracker: tracker,
      );
      security.setPinAuthentication(
        () async => (await security.verifyAppPin('174829')).verified,
      );
      expect(await security.unlockAccounts(), isTrue);
      await security.finalizeAccountUnlock();
      final restored = (await store.read()).single;
      expect(restored.notes, 'private note');
      expect(restored.tags, ['Personal']);
      expect(restored.secret, account.secret);
      await database.delete(database.encryptedVaultRecords).go();
    },
  );
}
