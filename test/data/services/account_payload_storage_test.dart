import 'dart:convert';

import 'package:auth_app/data/services/account_payload_database.dart';
import 'package:auth_app/data/services/account_payload_storage.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

String encrypted(int byte) =>
    'authly-vault-v1:${jsonEncode({
      'keyId': 'key',
      'authenticated': false,
      'passwordProtected': true,
      'nonce': base64Encode(List.filled(12, byte)),
      'mac': base64Encode(List.filled(16, byte)),
      'ciphertext': base64Encode(List.filled(32, byte)),
    })}';

void main() {
  late Map<String, String> data;
  late _Storage legacy;
  late AccountPayloadDatabase database;
  late DriftAccountPayloadStorage storage;

  setUp(() {
    data = {};
    legacy = _Storage();
    when(() => legacy.read(key: any(named: 'key')))
        .thenAnswer((call) async => data[call.namedArguments[#key]]);
    when(
      () => legacy.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      data[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    when(() => legacy.delete(key: any(named: 'key'))).thenAnswer((call) async {
      data.remove(call.namedArguments[#key]);
    });
    database = AccountPayloadDatabase(NativeDatabase.memory());
    storage = DriftAccountPayloadStorage(legacy: legacy, database: database);
  });
  tearDown(() => database.close());

  test(
    'moves encrypted primary and pending stage without changing ciphertext',
    () async {
      data.addAll({
        DriftAccountPayloadStorage.accountsKey: encrypted(1),
        DriftAccountPayloadStorage.stagingKey: encrypted(2),
        DriftAccountPayloadStorage.pendingKey: 'true',
        'tokn.vault.password_protected': 'true',
      });
      expect(
        await storage.read(key: DriftAccountPayloadStorage.accountsKey),
        encrypted(1),
      );
      expect(
        await storage.read(key: DriftAccountPayloadStorage.stagingKey),
        encrypted(2),
      );
      expect(
        await storage.read(key: DriftAccountPayloadStorage.pendingKey),
        'true',
      );
      expect(data, {'tokn.vault.password_protected': 'true'});
      await storage.write(
        key: DriftAccountPayloadStorage.accountsKey,
        value: encrypted(2),
      );
      await storage.delete(key: DriftAccountPayloadStorage.stagingKey);
      await storage.delete(key: DriftAccountPayloadStorage.pendingKey);
      expect(
        await storage.read(key: DriftAccountPayloadStorage.accountsKey),
        encrypted(2),
      );
      expect(
        await storage.read(key: DriftAccountPayloadStorage.stagingKey),
        isNull,
      );
    },
  );

  test('legacy plaintext stays in secure storage until encrypted', () async {
    data[DriftAccountPayloadStorage.accountsKey] = '[{"secret":"SECRET"}]';
    expect(
      await storage.read(key: DriftAccountPayloadStorage.accountsKey),
      contains('SECRET'),
    );
    expect(
      await database.select(database.encryptedVaultRecords).get(),
      isEmpty,
    );
    await storage.write(
      key: DriftAccountPayloadStorage.accountsKey,
      value: encrypted(1),
    );
    expect(
      await storage.read(key: DriftAccountPayloadStorage.accountsKey),
      encrypted(1),
    );
    expect(data, isEmpty);
    final rows = await database.select(database.encryptedVaultRecords).get();
    expect(rows.any((row) => row.value.contains('SECRET')), isFalse);
  });

  test('new database rejects plaintext account writes', () async {
    await expectLater(
      storage.write(
        key: DriftAccountPayloadStorage.accountsKey,
        value: '{"secret":"SECRET"}',
      ),
      throwsStateError,
    );
    expect(
      await database.readValue(DriftAccountPayloadStorage.accountsKey),
      isNull,
    );
  });

  test('metadata reads never open or migrate the account database', () async {
    data['tokn.vault.password_protected'] = 'true';
    expect(await storage.read(key: 'tokn.vault.password_protected'), 'true');
    verifyNever(() => legacy.read(key: DriftAccountPayloadStorage.accountsKey));
    expect(
      await database.select(database.encryptedVaultRecords).get(),
      isEmpty,
    );
  });

  test(
    'cleanup failure retains committed data and retries without overwriting',
    () async {
      data[DriftAccountPayloadStorage.accountsKey] = encrypted(1);
      when(() => legacy.delete(key: DriftAccountPayloadStorage.accountsKey))
          .thenThrow(StateError('storage unavailable'));
      await expectLater(
        storage.read(key: DriftAccountPayloadStorage.accountsKey),
        throwsStateError,
      );
      expect(
        await database.readValue(DriftAccountPayloadStorage.accountsKey),
        encrypted(1),
      );
      await database.writeValue(
        DriftAccountPayloadStorage.accountsKey,
        encrypted(2),
      );
      when(() => legacy.delete(key: DriftAccountPayloadStorage.accountsKey))
          .thenAnswer((_) async {
            data.remove(DriftAccountPayloadStorage.accountsKey);
          });
      expect(
        await storage.read(key: DriftAccountPayloadStorage.accountsKey),
        encrypted(2),
      );
      expect(data, isEmpty);
    },
  );
}
