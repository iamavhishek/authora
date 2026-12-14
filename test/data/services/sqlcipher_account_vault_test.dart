import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:authora/data/services/account_payload_database.dart';
import 'package:authora/data/services/account_payload_storage.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/data/services/sqlcipher_account_database.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/support/test_app.dart';
import '../../support/qr_stress_fixture.dart';

class _TestDatabase extends SqlCipherAccountDatabase {
  _TestDatabase(super.executor, this.failWrite);
  final bool Function() failWrite;
  @override
  Future<void> writeVault(
    List<AuthenticatorAccount> accounts,
    List<String> tags,
    void Function() checkSession,
  ) async {
    await super.writeVault(accounts, tags, checkSession);
    if (failWrite()) throw StateError('Simulated migration failure');
  }
}

class _CloseFailingDatabase extends SqlCipherAccountDatabase {
  _CloseFailingDatabase(super.executor);
  @override
  Future<void> close() async {
    await super.close();
    throw StateError('Simulated close failure');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late SqlCipherAccountVault vault;
  late TestAppHarness app;
  var failWrites = false;
  setUp(() async {
    failWrites = false;
    folder = await Directory.systemTemp.createTemp('tokn-sqlcipher-unit-');
    // Structural/migration tests use SQLite; native encryption is covered by
    // integration_test/sqlcipher_storage_test.dart with the actual plugin.
    vault = SqlCipherAccountVault(
      open: (_) async => _TestDatabase(
        NativeDatabase(File('${folder.path}/test.db')),
        () => failWrites,
      ),
    );
    app = TestAppHarness();
    await app.initialize(sqlCipherVault: vault);
  });

  test('databaseFileExists follows the configured database path', () async {
    final file = File('${folder.path}/path-check.db');
    final check = SqlCipherAccountVault(
      databasePath: () async => file.path,
    );
    expect(await check.databaseFileExists(), isFalse);
    await file.writeAsString('test');
    expect(await check.databaseFileExists(), isTrue);
  });

  test('legacy mOTP/Yandex rows are deleted on read', () async {
    final db = SqlCipherAccountDatabase(
      NativeDatabase(File('${folder.path}/legacy-rows.db')),
    );
    addTearDown(db.close);
    await db
        .into(db.vaultAccounts)
        .insert(
          VaultAccountsCompanion.insert(
            id: 'legacy-yaotp',
            record: jsonEncode({
              'schemaVersion': 2,
              'id': 'legacy-yaotp',
              'issuer': 'Yandex',
              'label': 'user',
              'secret': 'LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI',
              'config': {'type': 'yaotp', 'pinLength': 4, 'periodSeconds': 30},
            }),
            position: 0,
          ),
        );
    await db
        .into(db.vaultAccounts)
        .insert(
          VaultAccountsCompanion.insert(
            id: 'keep-totp',
            record: jsonEncode({
              'schemaVersion': 2,
              'id': 'keep-totp',
              'issuer': 'Example',
              'label': 'user',
              'secret': 'JBSWY3DPEHPK3PXP',
              'config': {
                'type': 'totp',
                'algorithm': 'SHA1',
                'digits': 6,
                'periodSeconds': 30,
              },
            }),
            position: 1,
          ),
        );
    final result = await db.readVault();
    expect(result.accounts.map((account) => account.id), ['keep-totp']);
    final remaining = await db.select(db.vaultAccounts).get();
    expect(remaining.map((row) => row.id), ['keep-totp']);
  });

  test('migration failure retains the legacy vault and can be retried with the password', () async {
    failWrites = true;
    await expectLater(
      app.security.setupVaultPassword(() async => 'Vault123!'),
      throwsStateError,
    );
    expect(await app.store.usesSqlCipher(), isFalse);
    expect(
      app.accountData['authly.accounts.v1'],
      startsWith(AccountVaultCipher.prefix),
    );
    failWrites = false;
    app.guard.lock();
    expect(
      await app.security.unlockWithPassword(() async => 'Vault123!'),
      isTrue,
    );
    await app.security.finalizeAccountUnlock();
    expect(await app.store.usesSqlCipher(), isTrue);
    expect(await app.store.read(), hasLength(1));
  });

  test('locking during a database transaction rolls back before closing the connection', () async {
    await app.security.setupVaultPassword(() async => 'Vault123!');
    final original = await app.store.read();
    var checks = 0;
    await expectLater(
      vault.run(
        (db) => db.writeVault(
          [original.single.copyWith(label: 'Must roll back')],
          [],
          () {
            if (++checks == 2) app.guard.lock();
            app.guard.requireUnlocked();
          },
        ),
      ),
      throwsStateError,
    );
    expect(vault.isOpen, isFalse);
    expect(
      await app.security.unlockWithPassword(() async => 'Vault123!'),
      isTrue,
    );
    await app.security.finalizeAccountUnlock();
    expect(await app.store.read(), original);
  });
  test('a failed database close cannot poison a later open', () async {
    final failing = SqlCipherAccountVault(
      open: (_) async => _CloseFailingDatabase(
        NativeDatabase(File('${folder.path}/close-failure.db')),
      ),
    );
    final key = Uint8List(32);
    await failing.open(key);
    expect(failing.isOpen, isTrue);
    failing.lock();
    // The failing close is swallowed so it cannot leave `_closing` failed.
    await failing.close();
    expect(failing.isOpen, isFalse);
    // A later open must work without restarting the app.
    await failing.open(key);
    expect(failing.isOpen, isTrue);
    await failing.close();
  });
  tearDown(() async {
    app.dispose();
    await vault.close();
    await folder.delete(recursive: true);
  });

  test('password setup migrates and retains only key metadata outside the database', () async {
    await app.security.setupVaultPassword(() async => 'Vault123!');
    await app.security.setAppLockEnabled(true);
    expect(await app.store.usesSqlCipher(), isTrue);
    expect(app.accountData['authly.accounts.v1'], isNull);
    expect((await app.store.read()).single.issuer, 'Integration service');
    final saved = jsonDecode(
      app.settingsData[RememberedVaultPassword.recordKey]!,
    );
    // The metadata identifies the protected credential; the credential itself
    // lives in the authentication-protected store.
    expect(saved['mode'], 'biometric');
    expect(saved['password'], isNull);
    expect(
      app.rememberedData[RememberedVaultPassword.recordKey],
      startsWith(SecureAccountStore.databaseCredentialPrefix),
    );
    expect(
      app.settingsData.values.whereType<String>().any(
        (value) => value.contains('Vault123!'),
      ),
      isFalse,
    );
  });

  test(
    'an existing device-key vault migrates to SQLCipher without a password',
    () async {
      // Simulate a pre-SQLCipher vault secured by the device key, but without a
      // user-configured vault password.
      await app.store.setAuthenticationRequired(false);
      expect(await app.store.usesSqlCipher(), isFalse);
      expect(
        app.accountData['authly.accounts.v1'],
        startsWith(AccountVaultCipher.prefix),
      );

      expect((await app.store.read()).single.issuer, 'Integration service');
      expect(await app.store.usesSqlCipher(), isTrue);
      expect(app.accountData['authly.accounts.v1'], isNull);
    },
  );

  test(
    'vault password verification accepts only the configured password',
    () async {
      await app.security.setupVaultPassword(() async => 'Vault123!');
      await expectLater(
        app.store.verifyVaultPassword('Wrong123!'),
        throwsFormatException,
      );
      await app.store.verifyVaultPassword('Vault123!');
      app.guard.lock();
      // A locked app is never unlocked by verifying the password.
      await expectLater(
        app.store.verifyVaultPassword('Vault123!'),
        throwsStateError,
      );
      expect(app.guard.isUnlocked, isFalse);
    },
  );

  test('routine unlock opens with the stored database key without reading the password wrapper', () async {
    await app.security.setupVaultPassword(() async => 'Vault123!');
    await app.security.setAppLockEnabled(true);
    app.guard.lock();
    app.keyReads.clear();
    expect(await app.security.unlockAccounts(), isTrue);
    await app.security.finalizeAccountUnlock();
    expect(await app.store.read(), hasLength(1));
    expect(app.keyReads, isEmpty);
  });

  test('a stale remembered database key allows explicit password recovery', () async {
    await app.security.setupVaultPassword(() async => 'Vault123!');
    await app.security.setAppLockEnabled(true);
    final original = await app.store.read();
    // A stale protected credential is treated like an invalid key: the OS read
    // succeeds, but the database rejects the key.
    app.rememberedData[RememberedVaultPassword.recordKey] =
        '${SecureAccountStore.databaseCredentialPrefix}${jsonEncode({'keyId': 'obsolete-vault', 'key': base64Encode(List.filled(32, 1))})}';
    app.guard.lock();
    var prompts = 0;
    expect(
      await app.security.unlockWithPassword(() async {
        prompts++;
        return 'Vault123!';
      }),
      isTrue,
    );
    expect(prompts, 1);
    await app.security.finalizeAccountUnlock();
    expect(await app.store.read(), original);
    // The stale credential is left untouched; the password still unlocks.
    app.guard.lock();
    expect(
      await app.security.unlockWithPassword(() async => 'Vault123!'),
      isTrue,
    );
    await app.security.finalizeAccountUnlock();
    expect(await app.store.read(), original);
  });

  test('100 ordinary database rows preserve order, notes, tags and updates across locking', () async {
    await app.security.setupVaultPassword(() async => 'Vault123!');
    final sample = (await app.store.read()).single;
    final accounts = List.generate(
      100,
      (index) => sample.copyWith(
        id: 'sql-$index',
        label: 'user-$index',
        notes: 'note-$index',
        tags: ['Work'],
      ),
    );
    await app.store.writeWithTags(accounts, ['Unused', 'Work']);
    await app.store.write([
      ...accounts.take(99),
      accounts.last.copyWith(label: 'Changed'),
    ]);
    app.guard.lock();
    expect(
      await app.security.unlockWithPassword(() async => 'Vault123!'),
      isTrue,
    );
    await app.security.finalizeAccountUnlock();
    final restored = await app.store.read();
    expect(restored, [
      ...accounts.take(99),
      accounts.last.copyWith(label: 'Changed'),
    ]);
    expect(await app.store.readTags(), ['Unused', 'Work']);
  });

  test('password recovery works and a wrong password cannot reuse an open connection', () async {
    await app.security.setupVaultPassword(() async => 'Vault123!');
    app.guard.lock();
    await expectLater(
      app.store.prepareUnlock(password: 'Wrong123!'),
      throwsFormatException,
    );
    expect(vault.isOpen, isFalse);
    await app.store.prepareUnlock(password: 'Vault123!');
    await app.store.finishPasswordUnlock(app.guard.epoch);
    expect(await app.store.read(), hasLength(1));
  });

  test('backup after key unlock requires the vault password and remains compatible', () async {
    await app.security.setupVaultPassword(() async => 'Vault123!');
    await app.security.setAppLockEnabled(true);
    app.guard.lock();
    expect(await app.security.unlockAccounts(), isTrue);
    await app.security.finalizeAccountUnlock();
    await expectLater(app.store.encryptExport('backup'), throwsStateError);
    await expectLater(
      app.store.encryptExport('backup', password: 'Wrong123!'),
      throwsFormatException,
    );
    final export = await app.store.encryptExport(
      'backup',
      password: 'Vault123!',
    );
    expect(
      await TransferPasswordCipher().decrypt(export, 'Vault123!'),
      'backup',
    );
  });

  test('existing encrypted account-row vault migrates with all 100 accounts and tags', () async {
    final database = AccountPayloadDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final storage = DriftAccountPayloadStorage(
      legacy: stressStorage({}),
      database: database,
    );
    final cipher = AccountVaultCipher(
      nativeInteractionTracker: app.tracker,
      deviceStorage: stressStorage({}),
      protectedStorage: stressStorage({}),
    );
    final old = SecureAccountStore(
      app.guard,
      payloadStorage: storage,
      vaultCipher: cipher,
    );
    await old.setVaultPassword('Vault123!');
    final sample = (await app.store.read()).single;
    final records = List.generate(
      100,
      (index) => sample.copyWith(id: 'legacy-$index', notes: 'Private $index'),
    );
    await old.writeWithTags(records, ['Legacy tag']);
    expect(
      await database.select(database.encryptedVaultRecords).get(),
      hasLength(102),
    );
    final migrated = SecureAccountStore(
      app.guard,
      payloadStorage: storage,
      vaultCipher: cipher,
      sqlCipherVault: vault,
    );
    app.guard.lock();
    await migrated.prepareUnlock(password: 'Vault123!');
    await migrated.finishPasswordUnlock(app.guard.epoch);
    expect(await migrated.read(), records);
    expect(await migrated.readTags(), ['Legacy tag']);
    expect(
      await database.select(database.encryptedVaultRecords).get(),
      hasLength(1),
    );
    app.guard.lock();
    await migrated.prepareUnlock(password: 'Vault123!');
    await migrated.finishPasswordUnlock(app.guard.epoch);
    expect(await migrated.read(), records);
  });
}
