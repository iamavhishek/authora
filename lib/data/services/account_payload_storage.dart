import 'dart:convert';

import 'package:authora/data/services/account_payload_database.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:drift/drift.dart';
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
  static const accountRowPrefix = 'account-row:';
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

  Future<void> retireLegacyVault() async {
    await database.transaction(() async {
      await (database.delete(database.encryptedVaultRecords)..where(
            (row) =>
                row.key.isIn(_payloadKeys) | row.key.like('$accountRowPrefix%'),
          ))
          .go();
    });
    for (final key in _payloadKeys) {
      await legacy.delete(key: key);
    }
  }

  Future<String?> readAccountRow(String key) async {
    if (!key.startsWith(accountRowPrefix)) {
      throw const FormatException('Invalid account row.');
    }
    return database.readValue(key);
  }

  /// Whether any encrypted account-row record exists in the Drift database.
  ///
  /// Used only to detect a half-migrated vault before treating a missing
  /// SQLCipher database as orphaned. Returns false when no rows remain.
  Future<bool> hasAccountRows() async {
    final row =
        await (database.select(database.encryptedVaultRecords)
              ..where(
                (row) => row.key.like('$accountRowPrefix%'),
              )
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  Future<Map<String, String>> readAccountRows(Set<String> keys) async {
    if (keys.any((key) => !key.startsWith(accountRowPrefix))) {
      throw const FormatException('Invalid account row.');
    }
    return database.readValues(keys);
  }

  Future<void> commitAccountRows({
    required String manifest,
    required Map<String, String> changedRows,
    required Set<String> retainedKeys,
    required void Function() checkSession,
  }) async {
    if (!await _ensureMigrated() ||
        !_encrypted(manifest) ||
        changedRows.entries.any(
          (entry) =>
              !entry.key.startsWith(accountRowPrefix) ||
              !_encrypted(entry.value),
        ) ||
        retainedKeys.any((key) => !key.startsWith(accountRowPrefix))) {
      throw StateError('Only encrypted account rows may be stored in Drift.');
    }
    await database.transaction(() async {
      checkSession();
      await database.writeValues(changedRows);
      await database.writeValue(accountsKey, manifest);
      await database.deleteValue(stagingKey);
      await database.deleteValue(pendingKey);
      final obsolete = database.delete(database.encryptedVaultRecords)
        ..where(
          (row) =>
              row.key.like('$accountRowPrefix%') &
              row.key.isNotIn(retainedKeys),
        );
      await obsolete.go();
      checkSession();
    });
  }
}
