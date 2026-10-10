import 'dart:convert';

import 'package:auth_app/data/services/account_payload_database.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class AccountPayloadStorage {
  Future<String?> read({required String key});
  Future<void> write({required String key, required String value});
  Future<void> delete({required String key});
}

class SecureStorageAccountPayloads implements AccountPayloadStorage {
  SecureStorageAccountPayloads(this.storage);
  final FlutterSecureStorage storage;
  @override
  Future<String?> read({required String key}) => storage.read(key: key);
  @override
  Future<void> write({required String key, required String value}) =>
      storage.write(key: key, value: value);
  @override
  Future<void> delete({required String key}) => storage.delete(key: key);
}

class DriftAccountPayloadStorage implements AccountPayloadStorage {
  DriftAccountPayloadStorage({
    required this.legacy,
    AccountPayloadDatabase? database,
  }) : database = database ?? AccountPayloadDatabase();

  final FlutterSecureStorage legacy;
  final AccountPayloadDatabase database;
  static const accountsKey = 'authly.accounts.v1';
  static const stagingKey = 'authly.accounts.v1.staging';
  static const pendingKey = 'authly.accounts.v1.pending';
  static const _migratedKey = 'legacy_migrated';
  static const _payloadKeys = {accountsKey, stagingKey, pendingKey};
  Future<bool>? _migration;

  bool _encrypted(String value) {
    if (!value.startsWith(AccountVaultCipher.prefix)) return false;
    try {
      final data = jsonDecode(
        value.substring(AccountVaultCipher.prefix.length),
      );
      return data is Map<String, dynamic> &&
          data['keyId'] is String &&
          data['authenticated'] is bool &&
          base64Decode(data['nonce'] as String).length == 12 &&
          base64Decode(data['mac'] as String).length == 16 &&
          base64Decode(data['ciphertext'] as String).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _ensureMigrated() async {
    final current = _migration ??= _migrate();
    try {
      final migrated = await current;
      if (!migrated) _migration = null;
      return migrated;
    } catch (_) {
      _migration = null;
      rethrow;
    }
  }

  Future<bool> _migrate() async {
    if (await database.readValue(_migratedKey) != 'true') {
      final values = <String, String>{};
      for (final key in _payloadKeys) {
        final value = await legacy.read(key: key);
        if (value != null) values[key] = value;
      }
      // Old plaintext vaults stay in secure storage until the existing
      // password-setup migration has encrypted them.
      for (final key in [accountsKey, stagingKey]) {
        final value = values[key];
        if (value != null && !_encrypted(value)) return false;
      }
      await database.transaction(() async {
        for (final entry in values.entries) {
          await database.writeValue(entry.key, entry.value);
        }
        await database.writeValue(_migratedKey, 'true');
      });
    }
    // Only remove the source after the whole encrypted snapshot commits.
    // A restart retries cleanup and never overwrites the committed database.
    for (final key in _payloadKeys) {
      await legacy.delete(key: key);
    }
    return true;
  }

  @override
  Future<String?> read({required String key}) async {
    if (!_payloadKeys.contains(key) || !await _ensureMigrated()) {
      return legacy.read(key: key);
    }
    return database.readValue(key);
  }

  @override
  Future<void> write({required String key, required String value}) async {
    if (!_payloadKeys.contains(key) || !await _ensureMigrated()) {
      await legacy.write(key: key, value: value);
      return;
    }
    if (key != pendingKey && !_encrypted(value)) {
      throw StateError(
        'Only encrypted account payloads may be stored in Drift.',
      );
    }
    if (key == pendingKey && value != 'true') {
      throw StateError('Invalid vault commit state.');
    }
    await database.writeValue(key, value);
  }

  @override
  Future<void> delete({required String key}) async {
    if (!_payloadKeys.contains(key) || !await _ensureMigrated()) {
      await legacy.delete(key: key);
    } else {
      await database.deleteValue(key);
    }
  }

  Future<void> close() => database.close();
}
