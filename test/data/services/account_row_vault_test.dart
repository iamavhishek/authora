import 'dart:convert';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_payload_database.dart';
import 'package:auth_app/data/services/account_payload_storage.dart';
import 'package:auth_app/data/services/account_transfer_codec.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';

import '../../support/qr_stress_fixture.dart';

class _Cipher extends AccountVaultCipher {
  _Cipher(
    NativeInteractionTracker tracker,
    FlutterSecureStorage keys,
    FlutterSecureStorage protected,
  ) : super(
        nativeInteractionTracker: tracker,
        deviceStorage: keys,
        protectedStorage: protected,
      );
  int encryptions = 0;
  int decryptions = 0;
  int encryptionBatches = 0;
  int decryptionBatches = 0;
  @override
  Future<List<String>> encryptMany(
    List<String> plaintexts, {
    required bool authenticated,
    bool rotate = false,
  }) {
    encryptions += plaintexts.length;
    if (plaintexts.isNotEmpty) encryptionBatches++;
    return super.encryptMany(
      plaintexts,
      authenticated: authenticated,
      rotate: rotate,
    );
  }

  @override
  Future<List<String>> decryptMany(
    List<String> payloads, {
    String? keyAccessPayload,
  }) {
    decryptions += payloads.length;
    if (payloads.isNotEmpty) decryptionBatches++;
    return super.decryptMany(payloads, keyAccessPayload: keyAccessPayload);
  }
}

class _Database extends AccountPayloadDatabase {
  _Database() : super(NativeDatabase.memory());
  bool failManifest = false;
  void Function(String)? afterWrite;
  int rowReadQueries = 0;
  @override
  Future<Map<String, String>> readValues(Set<String> keys) {
    rowReadQueries++;
    return super.readValues(keys);
  }

  @override
  Future<void> writeValues(Map<String, String> values) async {
    await super.writeValues(values);
    for (final key in values.keys) {
      afterWrite?.call(key);
    }
  }

  @override
  Future<void> writeValue(String key, String value) async {
    if (failManifest && key == DriftAccountPayloadStorage.accountsKey) {
      throw StateError('simulated disk failure');
    }
    await super.writeValue(key, value);
    afterWrite?.call(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Database database;
  late DriftAccountPayloadStorage storage;
  late _Cipher cipher;
  late SecureAccountStore store;
  late AccountAccessGuard guard;
  final sample = const AccountTransferCodec().demo().accounts.single;
  Future<Map<String, String>> rows() async => {
    for (final row
        in await database.select(database.encryptedVaultRecords).get())
      if (row.key.startsWith(DriftAccountPayloadStorage.accountRowPrefix))
        row.key: row.value,
  };
  Future<void> unlock() async {
    await store.prepareUnlock(password: 'RowVault123!');
    await store.finishPasswordUnlock(guard.epoch);
  }

  setUp(() async {
    database = _Database();
    final tracker = NativeInteractionTracker();
    addTearDown(tracker.dispose);
    addTearDown(database.close);
    storage = DriftAccountPayloadStorage(
      legacy: stressStorage({}),
      database: database,
    );
    cipher = _Cipher(tracker, stressStorage({}), stressStorage({}));
    guard = AccountAccessGuard()..unlock();
    store = SecureAccountStore(
      guard,
      payloadStorage: storage,
      vaultCipher: cipher,
    );
    await store.setVaultPassword('RowVault123!');
  });

  test(
    'changing one of 100 accounts encrypts only that row and the index',
    () async {
      final accounts = List.generate(
        100,
        (index) => sample.copyWith(id: 'id-$index', label: 'user-$index'),
      );
      final timing = Stopwatch()..start();
      await store.write(accounts);
      final initialWriteMs = timing.elapsedMicroseconds / 1000;
      final before = await rows();
      expect(before, hasLength(100));
      final encryptions = cipher.encryptions;
      final encryptionBatches = cipher.encryptionBatches;
      accounts[42] = accounts[42].copyWith(notes: 'Changed only this account');
      timing.reset();
      await store.write(accounts);
      final updateMs = timing.elapsedMicroseconds / 1000;
      final after = await rows();
      expect(cipher.encryptions - encryptions, 2);
      expect(cipher.encryptionBatches - encryptionBatches, 2);
      expect(after, hasLength(100));
      expect(
        before.keys.toSet().intersection(after.keys.toSet()),
        hasLength(99),
      );
      for (final key in before.keys.toSet().intersection(after.keys.toSet())) {
        expect(after[key], before[key]);
      }
      for (final value in after.values) {
        expect(value, startsWith(AccountVaultCipher.prefix));
        expect(value, isNot(contains(sample.secret)));
        expect(value, isNot(contains('Changed only this account')));
      }
      final decryptions = cipher.decryptions;
      timing.reset();
      expect((await store.read())[42].notes, accounts[42].notes);
      final warmReadMs = timing.elapsedMicroseconds / 1000;
      expect(
        cipher.decryptions - decryptions,
        0,
        reason: 'Unchanged reads use only the unlocked-session cache.',
      );
      guard.lock();
      timing.reset();
      await unlock();
      final unwrapMs = timing.elapsedMicroseconds / 1000;
      timing.reset();
      final decryptionBatches = cipher.decryptionBatches;
      final rowReadQueries = database.rowReadQueries;
      final restored = await store.read();
      expect(
        cipher.decryptionBatches - decryptionBatches,
        2,
        reason: 'One index and one batch for all 100 rows.',
      );
      expect(database.rowReadQueries - rowReadQueries, 1);
      final coldReadMs = timing.elapsedMicroseconds / 1000;
      debugPrint(
        '100-account timings (host debug): initial write ${initialWriteMs.toStringAsFixed(1)}ms, update ${updateMs.toStringAsFixed(1)}ms, warm read ${warmReadMs.toStringAsFixed(1)}ms, password unwrap ${unwrapMs.toStringAsFixed(1)}ms, cold row read ${coldReadMs.toStringAsFixed(1)}ms',
      );
      expect(
        restored.map((a) => a.toJson()).toList(),
        accounts.map((a) => a.toJson()).toList(),
      );
      final backup = const AccountTransferCodec().decode(
        const AccountTransferCodec().encode(
          AccountTransfer(restored, []),
          TransferFormat.json,
        ),
        TransferFormat.json,
      );
      expect(backup.accounts, hasLength(100));
    },
  );

  test(
    'existing single-payload vault migrates including Trash and tags',
    () async {
      final accounts = [
        sample,
        sample.copyWith(
          id: 'trash',
          deletedAt: DateTime.utc(2026),
          notes: 'Private trash note',
        ),
      ];
      final legacy = await cipher.encrypt(
        jsonEncode({
          'schemaVersion': 2,
          'accounts': accounts.map((a) => a.toJson()).toList(),
          'tags': ['Unused'],
        }),
        authenticated: false,
      );
      await database.writeValue(DriftAccountPayloadStorage.accountsKey, legacy);
      final restored = await store.read();
      expect(
        restored.map((a) => a.toJson()).toList(),
        accounts.map((a) => a.toJson()).toList(),
      );
      expect(await store.readTags(), contains('Unused'));
      expect(await rows(), hasLength(2));
      final manifest = await database.readValue(
        DriftAccountPayloadStorage.accountsKey,
      );
      expect(manifest, isNot(legacy));
      guard.lock();
      await unlock();
      expect((await store.read()).last.deletedAt, accounts.last.deletedAt);
    },
  );

  test(
    'failed commit rolls back changed rows and leaves the old vault readable',
    () async {
      await store.write([sample]);
      final before = await rows();
      final manifest = await database.readValue(
        DriftAccountPayloadStorage.accountsKey,
      );
      database.failManifest = true;
      await expectLater(
        store.write([sample.copyWith(notes: 'Failed change')]),
        throwsStateError,
      );
      database.failManifest = false;
      expect(await rows(), before);
      expect(
        await database.readValue(DriftAccountPayloadStorage.accountsKey),
        manifest,
      );
      expect((await store.read()).single.notes, sample.notes);
    },
  );

  test('failed migration preserves the original monolithic payload', () async {
    await store.write([sample]);
    final legacy = await cipher.encrypt(
      jsonEncode({
        'schemaVersion': 2,
        'accounts': [sample.toJson()],
      }),
      authenticated: false,
    );
    await database.writeValue(DriftAccountPayloadStorage.accountsKey, legacy);
    final before = await rows();
    database.failManifest = true;
    await expectLater(store.read(), throwsStateError);
    database.failManifest = false;
    expect(
      await database.readValue(DriftAccountPayloadStorage.accountsKey),
      legacy,
    );
    expect(await rows(), before);
    expect((await store.read()).single.secret, sample.secret);
  });

  test(
    'locking during a transaction rolls it back and clears session data',
    () async {
      await store.write([sample]);
      final before = await rows();
      database.afterWrite = (key) {
        if (key.startsWith(DriftAccountPayloadStorage.accountRowPrefix)) {
          guard.lock();
        }
      };
      await expectLater(
        store.write([sample.copyWith(notes: 'Interrupted')]),
        throwsStateError,
      );
      database.afterWrite = null;
      expect(await rows(), before);
      await expectLater(store.read(), throwsStateError);
      await unlock();
      expect((await store.read()).single.notes, sample.notes);
    },
  );

  test(
    'authentication-mode changes preserve unchanged row ciphertext',
    () async {
      await store.write([sample]);
      final before = await rows();
      await store.setAuthenticationRequired(true);
      expect(await rows(), before);
      guard.lock();
      await store.prepareUnlock(password: 'RowVault123!');
      guard.unlock();
      expect((await store.read()).single.secret, sample.secret);
      await store.write([sample.copyWith(notes: 'Protected update')]);
      await store.setAuthenticationRequired(false);
      guard.lock();
      await unlock();
      expect((await store.read()).single.notes, 'Protected update');
      expect(before, hasLength(1));
      expect(await rows(), hasLength(1));
    },
  );

  test('removing the last account removes its encrypted row', () async {
    await store.write([sample]);
    await store.write([]);
    expect(await rows(), isEmpty);
    guard.lock();
    await unlock();
    expect(await store.read(), isEmpty);
  });

  test(
    'saving unchanged accounts skips encryption and database commits',
    () async {
      await store.write([sample]);
      final encryptions = cipher.encryptions;
      final before = await rows();
      final manifest = await database.readValue(
        DriftAccountPayloadStorage.accountsKey,
      );
      await store.write([sample]);
      expect(cipher.encryptions, encryptions);
      expect(await rows(), before);
      expect(
        await database.readValue(DriftAccountPayloadStorage.accountsKey),
        manifest,
      );
    },
  );

  test(
    'an unsuccessful new unlock cannot reuse cached account plaintext',
    () async {
      await store.write([sample]);
      expect((await store.read()).single.secret, sample.secret);
      await expectLater(
        store.prepareUnlock(password: 'WrongVault123!'),
        throwsFormatException,
      );
      await expectLater(store.read(), throwsFormatException);
      guard.lock();
      await unlock();
      expect((await store.read()).single.secret, sample.secret);
    },
  );

  test('a changed row fails integrity verification after locking', () async {
    await store.write([sample]);
    final key = (await rows()).keys.single;
    await database.writeValue(
      key,
      await cipher.encrypt(
        jsonEncode(sample.copyWith(notes: 'Tampered').toJson()),
        authenticated: false,
      ),
    );
    guard.lock();
    await unlock();
    await expectLater(store.read(), throwsFormatException);
  });
}
