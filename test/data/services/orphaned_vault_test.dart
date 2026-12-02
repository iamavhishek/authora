import 'dart:convert';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/account_payload_database.dart';
import 'package:authora/data/services/account_payload_storage.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/qr_stress_fixture.dart';

class _Vault extends Mock implements SqlCipherAccountVault {}

const _keyId = '0123456789abcdef0123456789abcdef';
final _root =
    '${AccountVaultCipher.prefix}${jsonEncode({'authenticated': false, 'keyId': _keyId})}';

void main() {
  late _Vault vault;
  late AccountAccessGuard guard;
  late NativeInteractionTracker tracker;
  late Map<String, String> backing;
  late Map<String, String> deviceKeys;
  late Map<String, String> protectedKeys;
  late FlutterSecureStorage storage;
  late AccountVaultCipher cipher;

  SecureAccountStore buildStore({
    bool withVault = true,
    AccountPayloadStorage? payloadStorage,
  }) {
    return SecureAccountStore(
      guard,
      storage: payloadStorage == null ? storage : null,
      payloadStorage: payloadStorage,
      vaultCipher: cipher,
      sqlCipherVault: withVault ? vault : null,
    );
  }

  setUp(() {
    vault = _Vault();
    when(vault.databaseFileExists).thenAnswer((_) async => false);
    when(vault.lock).thenAnswer((_) {});
    guard = AccountAccessGuard();
    tracker = NativeInteractionTracker();
    backing = {};
    deviceKeys = {};
    protectedKeys = {};
    storage = stressStorage(backing);
    cipher = AccountVaultCipher(
      nativeInteractionTracker: tracker,
      deviceStorage: stressStorage(deviceKeys),
      protectedStorage: stressStorage(protectedKeys),
    );
  });

  tearDown(() => tracker.dispose());

  void withRoot() {
    backing[SecureAccountStore.sqlRootStorageKey] = _root;
  }

  group('isOrphaned', () {
    test('is false when no SQLCipher vault is configured', () async {
      withRoot();
      expect(await buildStore(withVault: false).isOrphaned(), isFalse);
    });

    test('is false when the SQLCipher root key is missing', () async {
      when(vault.databaseFileExists).thenAnswer((_) async => false);
      expect(await buildStore().isOrphaned(), isFalse);
    });

    test('is false when the database file still exists', () async {
      withRoot();
      when(vault.databaseFileExists).thenAnswer((_) async => true);
      expect(await buildStore().isOrphaned(), isFalse);
    });

    test('is false when the legacy primary payload exists', () async {
      withRoot();
      backing['authly.accounts.v1'] = 'legacy';
      expect(await buildStore().isOrphaned(), isFalse);
    });

    test('is false when the legacy staging payload exists', () async {
      withRoot();
      backing['authly.accounts.v1.staging'] = 'legacy';
      expect(await buildStore().isOrphaned(), isFalse);
    });

    test('is false when Drift still holds encrypted account rows', () async {
      final database = AccountPayloadDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final legacy = <String, String>{
        SecureAccountStore.sqlRootStorageKey: _root,
      };
      final drift = DriftAccountPayloadStorage(
        legacy: stressStorage(legacy),
        database: database,
      );
      await database.writeValue('account-row:abc', 'encrypted');
      expect(
        await buildStore(payloadStorage: drift).isOrphaned(),
        isFalse,
      );
    });

    test('is true when the key exists, the file is gone and no payload '
        'remains', () async {
      withRoot();
      expect(await buildStore().isOrphaned(), isTrue);
    });
  });

  group('discardOrphanedVault', () {
    test(
      'refuses and deletes nothing while the database file exists',
      () async {
        withRoot();
        backing[SecureAccountStore.passwordProtectionKey] = 'true';
        backing['authly.accounts.vault.authenticated'] = 'true';
        deviceKeys[_keyId] = 'device-key';
        protectedKeys[_keyId] = 'protected-key';
        when(vault.databaseFileExists).thenAnswer((_) async => true);

        await expectLater(
          buildStore().discardOrphanedVault(),
          throwsStateError,
        );

        expect(backing[SecureAccountStore.sqlRootStorageKey], _root);
        expect(backing[SecureAccountStore.passwordProtectionKey], 'true');
        expect(backing['authly.accounts.vault.authenticated'], 'true');
        expect(deviceKeys[_keyId], 'device-key');
        expect(protectedKeys[_keyId], 'protected-key');
        verifyNever(() => storage.delete(key: any(named: 'key')));
      },
    );

    test('refuses when a legacy payload makes the vault ambiguous', () async {
      withRoot();
      backing['authly.accounts.v1'] = 'legacy';

      await expectLater(
        buildStore().discardOrphanedVault(),
        throwsStateError,
      );

      expect(backing[SecureAccountStore.sqlRootStorageKey], _root);
      expect(backing['authly.accounts.v1'], 'legacy');
      expect(deviceKeys, isEmpty);
    });

    test('deletes exactly the orphaned vault metadata and keys', () async {
      withRoot();
      backing[SecureAccountStore.passwordProtectionKey] = 'true';
      backing['authly.accounts.vault.authenticated'] = 'true';
      backing['authly.theme_mode'] = 'dark';
      backing['authly.locale'] = 'ne';
      deviceKeys[_keyId] = 'device-key';
      deviceKeys['unrelated-device'] = 'keep-device';
      protectedKeys[_keyId] = 'protected-key';
      protectedKeys['unrelated-protected'] = 'keep-protected';

      await buildStore().discardOrphanedVault();

      expect(
        backing.containsKey(SecureAccountStore.sqlRootStorageKey),
        isFalse,
      );
      expect(
        backing.containsKey(SecureAccountStore.passwordProtectionKey),
        isFalse,
      );
      expect(
        backing.containsKey('authly.accounts.vault.authenticated'),
        isFalse,
      );
      expect(backing['authly.theme_mode'], 'dark');
      expect(backing['authly.locale'], 'ne');
      expect(deviceKeys.containsKey(_keyId), isFalse);
      expect(deviceKeys['unrelated-device'], 'keep-device');
      expect(protectedKeys.containsKey(_keyId), isFalse);
      expect(protectedKeys['unrelated-protected'], 'keep-protected');
    });
  });
}
