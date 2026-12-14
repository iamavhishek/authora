import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/account_payload_storage.dart';
import 'package:authora/data/services/account_row_vault.dart';
import 'package:authora/data/services/account_vault_cipher.dart';
import 'package:authora/data/services/otp/base32_codec.dart';
import 'package:authora/data/services/otp/steam_engine.dart';
import 'package:authora/data/services/sqlcipher_account_vault.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:authora/domain/models/auth_account.dart';
import 'package:authora/domain/models/authenticator_account.dart';
import 'package:authora/domain/models/authenticator_config.dart';
import 'package:authora/domain/models/hash_algorithm.dart';
import 'package:authora/domain/models/tag_names.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureAccountStore {
  SecureAccountStore(
    this._accessGuard, {
    FlutterSecureStorage? storage,
    AccountPayloadStorage? payloadStorage,
    AccountVaultCipher? vaultCipher,
    SqlCipherAccountVault? sqlCipherVault,
  }) : _storage =
           payloadStorage ??
           (storage != null
               ? SecureStorageAccountPayloads(storage)
               : DriftAccountPayloadStorage(legacy: legacyStorage)),
       _vaultCipher = vaultCipher,
       _sqlVault = sqlCipherVault {
    _rows = _storage is DriftAccountPayloadStorage && vaultCipher != null
        ? AccountRowVault(_storage, vaultCipher)
        : null;
    _accessGuard.addLockListener(() => _rows?.clear());
    _accessGuard.addLockListener(() => _tagCatalog = const []);
    if (vaultCipher != null) _accessGuard.addLockListener(vaultCipher.clear);
    if (sqlCipherVault != null) {
      _accessGuard.addLockListener(sqlCipherVault.lock);
    }
  }
  static const legacyStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      resetOnError: false,
      migrateWithBackup: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.unlocked_this_device,
      useSecureEnclave: true,
    ),
    // No App Groups are used, so skip the data-protection keychain
    // on macOS: it would require the Keychain Sharing entitlement
    // plus provisioning, and the app would then only launch on the
    // Mac that built it for free developer accounts.
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );
  static const _accountsKey = 'authly.accounts.v1';
  static const _stagingKey = 'authly.accounts.v1.staging';
  static const _pendingKey = 'authly.accounts.v1.pending';
  static final RegExp _base32Pattern = RegExp(r'^[A-Z2-7]+=*$');
  final AccountAccessGuard _accessGuard;
  final AccountPayloadStorage _storage;
  final AccountVaultCipher? _vaultCipher;
  final SqlCipherAccountVault? _sqlVault;
  static const _sqlRootKey = 'tokn.sqlcipher.key-envelope.v1';
  static const sqlRootStorageKey = _sqlRootKey;
  static const passwordProtectionKey = 'tokn.vault.password_protected';
  static const databaseCredentialPrefix = 'tokn-sqlcipher-key-v1:';

  Future<String?> _sqlRoot() => _sqlVault == null
      ? Future<String?>.value()
      : _storage.read(key: _sqlRootKey);

  Future<bool> usesSqlCipher() async => await _sqlRoot() != null;

  Future<String?> databaseUnlockCredential() async {
    final root = await _sqlRoot();
    if (root == null || _vaultCipher == null) return null;
    final key = _vaultCipher.copyUnlockedKey(root);
    try {
      return '$databaseCredentialPrefix${jsonEncode({'keyId': _vaultCipher.envelope(root)['keyId'], 'key': base64Encode(key)})}';
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  Future<void> prepareDatabaseUnlock(String credential) async {
    final epoch = accessEpoch;
    _rows?.clear();
    _vaultCipher?.clear();
    _sqlVault?.lock();
    final root = await _sqlRoot();
    if (root == null || _vaultCipher == null) {
      throw StateError('SQLCipher vault is unavailable.');
    }
    final data = jsonDecode(
      credential.substring(databaseCredentialPrefix.length),
    ) as Map<String, dynamic>;
    if (data['keyId'] != _vaultCipher.envelope(root)['keyId']) {
      throw StateError('Invalid database credential.');
    }
    final key = Uint8List.fromList(base64Decode(data['key'] as String));
    try {
      if (epoch != accessEpoch) {
        throw StateError('Account authentication expired.');
      }
      await _vaultCipher.prepareDatabaseKey(root, key);
      await _sqlVault!.open(key);
      await _verifySqlInitialized();
      if (epoch != accessEpoch) {
        throw StateError('Account authentication expired.');
      }
    } catch (_) {
      _vaultCipher.clear();
      _sqlVault?.lock();
      rethrow;
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  Future<void> _verifySqlInitialized() async {
    final result = await _sqlVault!.run(
      (db) => db
          .customSelect(
            "SELECT value FROM vault_metadata WHERE key = 'initialized'",
          )
          .get(),
    );
    if (result.length != 1 || result.single.read<String>('value') != 'true') {
      throw StateError('The encrypted database is missing or incomplete.');
    }
  }

  late final AccountRowVault? _rows;
  Future<void> _writes = Future<void>.value();
  List<String> _tagCatalog = const [];

  Future<List<String>> readTags() => _serialize(() async {
    final epoch = _accessGuard.epoch;
    final accounts = await _readInternal();
    _requireSession(epoch);
    return TagNames.normalize([
      ..._tagCatalog,
      ...accounts.expand((account) => account.tags),
    ]);
  });

  Future<String> createTag(String name) => _serialize(() async {
    final epoch = _accessGuard.epoch;
    final trimmed = name.trim();
    if (trimmed.isEmpty || trimmed.length > 64) {
      throw const FormatException('Enter a tag name (up to 64 characters).');
    }
    final accounts = await _readInternal();
    _requireSession(epoch);
    final tags = TagNames.normalize([
      ..._tagCatalog,
      ...accounts.expand((account) => account.tags),
    ]);
    final existing = tags
        .where((tag) => tag.toLowerCase() == trimmed.toLowerCase())
        .firstOrNull;
    final tag = existing ?? trimmed;
    await _writeInternal(accounts, tags: TagNames.normalize([...tags, tag]));
    _requireSession(epoch);
    return tag;
  });

  Future<void> renameTag(
    String name,
    String replacement,
  ) => _serialize(() async {
    final epoch = _accessGuard.epoch;
    final trimmed = replacement.trim();
    if (trimmed.isEmpty || trimmed.length > 64) {
      throw const FormatException('Enter a tag name (up to 64 characters).');
    }
    final accounts = await _readInternal();
    _requireSession(epoch);
    final catalog = TagNames.normalize([
      ..._tagCatalog,
      ...accounts.expand((account) => account.tags),
    ]);
    final target =
        catalog
            .where(
              (tag) =>
                  tag.toLowerCase() == trimmed.toLowerCase() &&
                  tag.toLowerCase() != name.toLowerCase(),
            )
            .firstOrNull ??
        trimmed;
    List<String> rename(List<String> tags) => TagNames.normalize(
      tags.map((tag) => tag.toLowerCase() == name.toLowerCase() ? target : tag),
    );
    await _writeInternal(
      accounts
          .map((account) => account.copyWith(tags: rename(account.tags)))
          .toList(),
      tags: rename(catalog),
      replaceTagCatalog: true,
    );
    _requireSession(epoch);
  });

  Future<void> deleteTag(String name) => _serialize(() async {
    final epoch = _accessGuard.epoch;
    final accounts = await _readInternal();
    _requireSession(epoch);
    List<String> remove(List<String> tags) =>
        tags.where((tag) => tag.toLowerCase() != name.toLowerCase()).toList();
    await _writeInternal(
      accounts
          .map((account) => account.copyWith(tags: remove(account.tags)))
          .toList(),
      tags: remove(_tagCatalog),
      replaceTagCatalog: true,
    );
    _requireSession(epoch);
  });

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final completion = Completer<T>();
    _writes = _writes.then((_) async {
      try {
        completion.complete(await operation());
      } catch (error, stack) {
        completion.completeError(error, stack);
      }
    });
    return completion.future;
  }

  Future<bool> requiresAuthentication() async {
    final root = await _sqlRoot();
    if (root != null) {
      return _vaultCipher!.envelope(root)['authenticated'] == true;
    }
    return await _storage.read(key: 'authly.accounts.vault.authenticated') ==
        'true';
  }

  Future<bool> requiresPassword() async {
    final root = await _sqlRoot();
    if (root != null) {
      return _vaultCipher!.envelope(root)['passwordProtected'] == true;
    }
    final pending = await _storage.read(key: _pendingKey) == 'true';
    final payload = await _storage.read(
      key: pending ? _stagingKey : _accountsKey,
    );
    return payload != null &&
        payload.startsWith(AccountVaultCipher.prefix) &&
        _vaultCipher?.envelope(payload)['passwordProtected'] == true;
  }

  Future<bool?> passwordProtectionStatus() async {
    final value = await _storage.read(key: passwordProtectionKey);
    return value == null ? null : value == 'true';
  }

  /// Whether the SQLCipher key survived but its database and every legacy
  /// payload did not.
  ///
  /// All three conditions are required so a path change or a half-migrated
  /// vault is never treated as orphaned. Only reads existence: no key material
  /// is decrypted, so this is safe before the app-access challenge.
  Future<bool> isOrphaned() async {
    final vault = _sqlVault;
    if (vault == null) return false;
    final root = await _sqlRoot();
    if (root == null) return false;
    if (await _hasLegacyPayload()) return false;
    return !await vault.databaseFileExists();
  }

  Future<bool> _hasLegacyPayload() async {
    if (await _storage.read(key: _accountsKey) != null) return true;
    if (await _storage.read(key: _stagingKey) != null) return true;
    final storage = _storage;
    if (storage is DriftAccountPayloadStorage) {
      return storage.hasAccountRows();
    }
    return false;
  }

  /// Deletes the leftover key metadata for an orphaned vault.
  ///
  /// Refuses unless [isOrphaned] still holds, so a database that exists (or a
  /// mixed/partially migrated vault) can never be discarded. The database file
  /// itself is untouched: it does not exist. Best-effort key deletion never
  /// prompts and never blocks recovery.
  Future<void> discardOrphanedVault() async {
    if (!await isOrphaned()) {
      throw StateError('The encrypted database is still present.');
    }
    final root = await _sqlRoot();
    if (root == null) {
      throw StateError('No encrypted vault was found.');
    }
    final cipher = _vaultCipher;
    String? keyId;
    if (cipher != null) {
      keyId = cipher.envelope(root)['keyId'] as String;
    }
    _accessGuard.lock();
    if (cipher != null && keyId != null) {
      await cipher.discardKey(keyId);
    }
    await _storage.delete(key: _sqlRootKey);
    await _storage.delete(key: passwordProtectionKey);
    await _storage.delete(key: 'authly.accounts.vault.authenticated');
  }

  bool passwordProtectedFromRoot(String? root) =>
      root != null &&
      _vaultCipher != null &&
      _vaultCipher.envelope(root)['passwordProtected'] == true;

  /// Whether this session can access the vault right now: the access guard is
  /// unlocked, an encryption key is loaded, and SQLCipher (when used) has an
  /// open database. Used so onboarding never completes around a locked vault.
  Future<bool> isVaultReady() async {
    if (!_accessGuard.isUnlocked) return false;
    final cipher = _vaultCipher;
    if (cipher == null || !cipher.hasUnlockedKey) return false;
    final root = await _sqlRoot();
    if (root == null) return true;
    return _sqlVault?.isOpen ?? false;
  }

  /// Verifies [password] against the unlocked vault's password-wrapped key.
  ///
  /// Throws [FormatException] for a wrong password so the password dialog can
  /// show its "incorrect password" message. A locked vault is never unlocked
  /// by this check: the guard throws before any key material is inspected.
  Future<void> verifyVaultPassword(String password) async {
    _accessGuard.requireUnlocked();
    final root = await _sqlRoot() ?? await _storage.read(key: _accountsKey);
    if (root == null || _vaultCipher == null) {
      throw StateError('Your vault password is unavailable.');
    }
    await _vaultCipher.verifyExportPassword(root, password);
  }

  Future<void> setVaultPassword(String password) => _serialize(() async {
    final error = TransferPasswordCipher.validate(password);
    if (error != null) throw FormatException(error);
    if (_vaultCipher == null) {
      throw StateError('Account cipher is unavailable.');
    }
    if (await requiresPassword()) {
      throw StateError('A vault password is already configured.');
    }
    final epoch = accessEpoch;
    await _readInternal();
    _requireSession(epoch);
    _vaultCipher.usePassword(password);
    try {
      await _changeAuthenticationRequired(
        false,
        wrapPassword: true,
      );
      if (_sqlVault != null) await _readInternal();
    } catch (_) {
      _rows?.clear();
      _vaultCipher.clear();
      rethrow;
    }
  });

  Future<String> encryptExport(String plaintext, {String? password}) =>
      _serialize(() async {
        _accessGuard.requireUnlocked();
        if (_vaultCipher == null || !await requiresPassword()) {
          throw StateError('Set up your vault password first.');
        }
        final epoch = accessEpoch;
        if (password != null) {
          final root =
              await _sqlRoot() ?? await _storage.read(key: _accountsKey);
          if (root == null) throw StateError('Vault is unavailable.');
          await _vaultCipher.verifyExportPassword(root, password);
          _requireSession(epoch);
        }
        final encrypted = await _vaultCipher.encryptExport(
          plaintext,
          exportPassword: password,
        );
        _requireSession(epoch);
        return encrypted;
      });

  Future<void> prepareUnlock({String? password}) async {
    // An unlock must unwrap the OS-protected key, never reuse a cached key.
    _rows?.clear();
    _vaultCipher?.clear();
    _sqlVault?.lock();
    if (password != null) _vaultCipher?.usePassword(password);
    final root = await _sqlRoot();
    if (root != null) {
      final epoch = accessEpoch;
      final cipher = _vaultCipher!;
      await cipher.prepare(root);
      final key = cipher.copyUnlockedKey(root);
      try {
        await _sqlVault!.open(key);
        await _verifySqlInitialized();
        if (epoch != accessEpoch) {
          throw StateError('Account authentication expired.');
        }
      } catch (_) {
        cipher.clear();
        _sqlVault?.lock();
        rethrow;
      } finally {
        key.fillRange(0, key.length, 0);
      }
      return;
    }
    final pending = await _storage.read(key: _pendingKey) == 'true';
    final payload = await _storage.read(
      key: pending ? _stagingKey : _accountsKey,
    );
    if (payload == null ||
        !payload.startsWith(AccountVaultCipher.prefix) ||
        _vaultCipher == null ||
        (_vaultCipher.envelope(payload)['authenticated'] != true &&
            _vaultCipher.envelope(payload)['passwordProtected'] != true)) {
      throw StateError('The authenticated vault is unavailable.');
    }
    await _vaultCipher.prepare(payload);
  }

  Future<String?> recoverLegacyPassword() async {
    final epoch = accessEpoch;
    final pending = await _storage.read(key: _pendingKey) == 'true';
    final payload = await _storage.read(
      key: pending ? _stagingKey : _accountsKey,
    );
    if (epoch != accessEpoch || payload == null || _vaultCipher == null) {
      return null;
    }
    final password = await _vaultCipher.recoverLegacyPassword(payload);
    return epoch == accessEpoch ? password : null;
  }

  void addLockListener(void Function() listener) =>
      _accessGuard.addLockListener(listener);

  void clearVaultKey() => _accessGuard.lock();

  int get accessEpoch => _accessGuard.epoch;

  Future<void> finishPasswordUnlock(int expectedEpoch) async {
    if (expectedEpoch != accessEpoch) {
      throw StateError('Account authentication session expired.');
    }
    _accessGuard.unlock();
    try {
      // One-time compatibility cleanup for vaults created by older versions.
      await setAuthenticationRequired(false);
      await _serialize(() async {
        if (await usesSqlCipher()) return;
        final payload = await _storage.read(key: _accountsKey);
        if (payload != null && _vaultCipher != null) {
          await _vaultCipher.removeLegacyDeviceUnlock(payload);
          _requireSession(expectedEpoch);
        }
      });
      if (_sqlVault != null && !await usesSqlCipher()) {
        await _serialize(_readInternal);
      }
    } catch (_) {
      _accessGuard.lock();
      rethrow;
    }
  }

  Future<void> setAuthenticationRequired(bool enabled) =>
      _serialize(() => _changeAuthenticationRequired(enabled));

  Future<void> _changeAuthenticationRequired(
    bool enabled, {
    bool wrapPassword = false,
  }) async {
    if (_vaultCipher == null) {
      throw StateError('Authenticated storage is unavailable.');
    }
    final epoch = _accessGuard.epoch;
    final root = await _sqlRoot();
    if (root != null) {
      _requireSession(epoch);
      final updated = await _vaultCipher.changeAuthentication(root, enabled);
      _requireSession(epoch);
      if (updated != root) {
        await _storage.write(key: _sqlRootKey, value: updated);
        _requireSession(epoch);
        if (await _sqlRoot() != updated) {
          throw StateError('Database key verification failed.');
        }
        await _vaultCipher.deleteObsoleteKey(root, updated);
      }
      return;
    }
    // Captured before the read below, which may persist a v1 -> v2 schema
    // migration as a side effect.
    final previous = await _storage.read(key: _accountsKey);
    final pendingBefore = await _storage.read(key: _pendingKey) == 'true';
    if (!wrapPassword &&
        !pendingBefore &&
        previous != null &&
        previous.startsWith(AccountVaultCipher.prefix)) {
      _accessGuard.requireUnlocked();
      final updated = await _vaultCipher.changeAuthentication(
        previous,
        enabled,
      );
      _requireSession(epoch);
      if (updated != previous) {
        await _commit(encoded: updated, epoch: epoch);
        await _vaultCipher.deleteObsoleteKey(previous, updated);
      }
      return;
    }
    final accounts = await _readInternal();
    _requireSession(epoch);
    var committed = false;
    try {
      final plaintext = _encodeEnvelope(accounts);
      final encrypted = await _vaultCipher.encrypt(
        plaintext,
        authenticated: enabled,
        rotate: true,
      );
      if (await _vaultCipher.decrypt(encrypted) != plaintext) {
        throw StateError('Account migration verification failed.');
      }
      _requireSession(epoch);
      await _commit(encoded: encrypted, epoch: epoch);
      committed = true;
      if (previous != null) {
        await _vaultCipher.deleteObsoleteKey(previous, encrypted);
      }
    } catch (_) {
      if (!committed && !pendingBefore) {
        // A cancelled/failed authentication change must leave the previous
        // payload intact — including reverting a schema migration that the
        // initial read above may have persisted. Skipped when an interrupted
        // write was already recovered above.
        _requireSession(epoch);
        if (previous == null) {
          await _storage.delete(key: _accountsKey);
        } else {
          await _storage.write(key: _accountsKey, value: previous);
        }
        await _storage.delete(key: _pendingKey);
        await _storage.delete(key: _stagingKey);
      }
      rethrow;
    }
  }

  Future<List<AuthenticatorAccount>> read() => _serialize(_readInternal);

  Future<void> _migrateSql(
    List<AuthenticatorAccount> accounts,
    String previous,
    int epoch,
  ) async {
    _requireSession(epoch);
    final key = _vaultCipher!.copyUnlockedKey(previous);
    var committed = false;
    try {
      await _sqlVault!.open(key);
      await _sqlVault.run(
        (db) =>
            db.writeVault(accounts, _tagCatalog, () => _requireSession(epoch)),
      );
      final roundTrip = await _sqlVault.run((db) => db.readVault());
      if (jsonEncode(
                roundTrip.accounts.map((account) => account.toJson()).toList(),
              ) !=
              jsonEncode(
                accounts.map((account) => account.toJson()).toList(),
              ) ||
          jsonEncode(roundTrip.tags) != jsonEncode(_tagCatalog)) {
        throw StateError('SQLCipher migration verification failed.');
      }
      _requireSession(epoch);
      // Only key-access metadata remains outside the encrypted database.
      final bootstrap = await _vaultCipher.encrypt(
        '{}',
        authenticated: _vaultCipher.envelope(previous)['authenticated'] as bool,
      );
      if (await _vaultCipher.decrypt(bootstrap) != '{}') {
        throw StateError('Database key verification failed.');
      }
      _requireSession(epoch);
      await _storage.write(key: _sqlRootKey, value: bootstrap);
      if (await _sqlRoot() != bootstrap) {
        throw StateError('Database pointer verification failed.');
      }
      committed = true;
      _requireSession(epoch);
      _rows?.clear();
      // Cleanup after the verified pointer switch. A cleanup failure does
      // not roll back a committed database or overwrite it with old data.
      try {
        if (_storage is DriftAccountPayloadStorage) {
          await _storage.retireLegacyVault();
        } else {
          for (final key in [_accountsKey, _stagingKey, _pendingKey]) {
            await _storage.delete(key: key);
          }
        }
      } catch (_) {}
    } catch (_) {
      if (!committed) {
        await _storage.delete(key: _sqlRootKey);
        _sqlVault!.lock();
      }
      rethrow;
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  Future<List<AuthenticatorAccount>> _readInternal() async {
    _accessGuard.requireUnlocked();
    final epoch = _accessGuard.epoch;
    final root = await _sqlRoot();
    _requireSession(epoch);
    if (root != null) {
      if (!_sqlVault!.isOpen) {
        final cipher = _vaultCipher!;
        await cipher.prepare(root);
        final key = cipher.copyUnlockedKey(root);
        try {
          await _sqlVault.open(key);
          await _verifySqlInitialized();
        } finally {
          key.fillRange(0, key.length, 0);
        }
      }
      final data = await _sqlVault.run((db) => db.readVault());
      _requireSession(epoch);
      for (final account in data.accounts) {
        validateAccount(account);
      }
      _tagCatalog = TagNames.normalize(data.tags);
      return data.accounts;
    }
    final pending = await _storage.read(key: _pendingKey) == 'true';
    _requireSession(epoch);
    if (pending) {
      return _recoverStagedAccounts(primaryWasCorrupt: false);
    }
    final raw = await _storage.read(key: _accountsKey);
    _requireSession(epoch);
    if (raw == null || raw.isEmpty) {
      _tagCatalog = const [];
      return const [];
    }
    final cached = _rows?.cachedAccounts(raw);
    if (cached != null && _sqlVault == null) return cached;
    try {
      final plaintext = await _vaultCipher?.decrypt(raw) ?? raw;
      final accounts = await _decodeMaybeMigrate(
        plaintext,
        previousRaw: raw,
        epoch: epoch,
      );
      _requireSession(epoch);
      _accessGuard.requireUnlocked();
      // SQLCipher is the sole at-rest encryption layer for native installs.
      // Older vaults encrypted each payload before storing it in Drift; after
      // a successful authenticated read, move every such vault into the
      // SQLCipher database regardless of whether it has a vault password.
      // The small bootstrap record left outside the database contains no
      // account data: it only selects and protects the database key.
      if (_sqlVault != null && raw.startsWith(AccountVaultCipher.prefix)) {
        await _migrateSql(accounts, _lastEncoded ?? raw, epoch);
      } else if (_rows != null &&
          raw.startsWith(AccountVaultCipher.prefix) &&
          !AccountRowVault.isManifest(jsonDecode(plaintext))) {
        await _rows.write(
          accounts,
          _tagCatalog,
          _lastEncoded ?? raw,
          () => _requireSession(epoch),
        );
      }
      return accounts;
    } on FormatException {
      throw const FormatException('Secure account data is corrupted.');
    }
  }

  void _requireSession(int epoch) {
    _accessGuard.requireUnlocked();
    if (epoch != _accessGuard.epoch) {
      throw StateError('Account access session expired.');
    }
  }

  Future<void> write(List<AuthenticatorAccount> accounts) =>
      _serialize(() => _writeInternal(accounts));

  Future<void> writeWithTags(
    List<AuthenticatorAccount> accounts,
    List<String> tags,
  ) => _serialize(() async {
    if (tags.any((tag) => tag.trim().isEmpty || tag.trim().length > 64)) {
      throw const FormatException('Enter a tag name (up to 64 characters).');
    }
    await _writeInternal(accounts, tags: tags);
  });

  Future<void> _writeInternal(
    List<AuthenticatorAccount> accounts, {
    List<String>? tags,
    bool replaceTagCatalog = false,
  }) async {
    _accessGuard.requireUnlocked();
    for (final account in accounts) {
      validateAccount(account);
    }
    final epoch = _accessGuard.epoch;
    // Preserve the independent catalog during every account write.
    await _readInternal();
    _requireSession(epoch);
    final catalog = TagNames.normalize([
      ...?tags,
      if (!replaceTagCatalog) ..._tagCatalog,
      ...accounts.expand((account) => account.tags),
    ]);
    if (await usesSqlCipher()) {
      await _sqlVault!.run(
        (db) => db.writeVault(accounts, catalog, () => _requireSession(epoch)),
      );
      _requireSession(epoch);
      _tagCatalog = catalog;
      return;
    }
    final primary = await _storage.read(key: _accountsKey);
    _requireSession(epoch);
    if (primary != null && primary.startsWith(AccountVaultCipher.prefix)) {
      if (_vaultCipher == null) {
        throw StateError('Account cipher is unavailable.');
      }
      if (_rows != null) {
        await _rows.write(
          accounts,
          catalog,
          primary,
          () => _requireSession(epoch),
        );
        _requireSession(epoch);
        _tagCatalog = catalog;
        return;
      }
    }
    var encoded = _encodeEnvelope(accounts, tags: catalog);
    if (primary != null && primary.startsWith(AccountVaultCipher.prefix)) {
      final cipher = _vaultCipher!;
      await cipher.prepare(primary);
      encoded = await cipher.encrypt(
        encoded,
        authenticated: cipher.envelope(primary)['authenticated'] as bool,
      );
    }
    await _commit(encoded: encoded, epoch: epoch);
    _requireSession(epoch);
    _tagCatalog = catalog;
  }

  Future<void> _commit({required String encoded, required int epoch}) async {
    _requireSession(epoch);
    await _storage.write(key: _stagingKey, value: encoded);
    await _storage.write(key: _pendingKey, value: 'true');
    _requireSession(epoch);
    if (encoded.startsWith(AccountVaultCipher.prefix)) {
      await _storage.write(
        key: 'authly.accounts.vault.authenticated',
        value: _vaultCipher!.envelope(encoded)['authenticated'].toString(),
      );
      await _storage.write(
        key: 'tokn.vault.password_protected',
        value: (_vaultCipher.envelope(encoded)['passwordProtected'] == true)
            .toString(),
      );
      _requireSession(epoch);
    }
    await _storage.write(key: _accountsKey, value: encoded);
    await _storage.delete(key: _pendingKey);
    await _storage.delete(key: _stagingKey);
  }

  Future<List<AuthenticatorAccount>> _recoverStagedAccounts({
    required bool primaryWasCorrupt,
  }) async {
    final epoch = _accessGuard.epoch;
    final staged = await _storage.read(key: _stagingKey);
    _requireSession(epoch);
    if (staged == null || staged.isEmpty) {
      if (primaryWasCorrupt) {
        throw const FormatException('Secure account data is corrupted.');
      }
      return const [];
    }
    try {
      final plaintext = await _vaultCipher?.decrypt(staged) ?? staged;
      final accounts = await _decodeMaybeMigrate(
        plaintext,
        previousRaw: staged,
        epoch: epoch,
      );
      _requireSession(epoch);
      _accessGuard.requireUnlocked();
      await _storage.write(key: _accountsKey, value: _lastEncoded ?? staged);
      await _storage.delete(key: _pendingKey);
      await _storage.delete(key: _stagingKey);
      _requireSession(epoch);
      return accounts;
    } on FormatException {
      throw const FormatException('Secure account data is corrupted.');
    }
  }

  /// Encoded v2 payload produced by the latest migration, if any.
  /// Used by recovery so a migrated payload is what gets promoted.
  String? _lastEncoded;

  String _encodeEnvelope(
    List<AuthenticatorAccount> accounts, {
    List<String>? tags,
  }) => jsonEncode({
    'schemaVersion': AuthenticatorAccount.currentSchemaVersion,
    'accounts': accounts.map((a) => a.toJson()).toList(),
    if ((tags ?? _tagCatalog).isNotEmpty) 'tags': tags ?? _tagCatalog,
  });

  /// Decodes a decrypted vault payload. A legacy v1 list is migrated to the
  /// v2 envelope, persisted through the staged atomic path, read back, and
  /// semantically compared before being returned. Any failure retains the
  /// old payload and surfaces a recoverable error.
  Future<List<AuthenticatorAccount>> _decodeMaybeMigrate(
    String plaintext, {
    required String previousRaw,
    required int epoch,
  }) async {
    final decoded = jsonDecode(plaintext);
    if (AccountRowVault.isManifest(decoded)) {
      if (_rows == null) {
        throw const FormatException('Account row storage is unavailable.');
      }
      final manifest = decoded as Map<String, dynamic>;
      final tags = manifest['tags'];
      if (tags is! List ||
          tags.any(
            (tag) => tag is! String || tag.trim().isEmpty || tag.length > 64,
          )) {
        throw const FormatException('Invalid tag catalog.');
      }
      final accounts = await _rows.read(
        manifest,
        previousRaw,
        () => _requireSession(epoch),
      );
      final kept = accounts
          .where((account) => account.config is! LegacyConfig)
          .toList(growable: false);
      if (kept.length != accounts.length) {
        await _rows.write(
          kept,
          tags.cast<String>(),
          previousRaw,
          () => _requireSession(epoch),
        );
        _requireSession(epoch);
      }
      for (final account in kept) {
        validateAccount(account);
      }
      _requireSession(epoch);
      _tagCatalog = TagNames.normalize(tags.cast<String>());
      _lastEncoded = null;
      return kept;
    }
    if (decoded is List<dynamic>) {
      _tagCatalog = const [];
      return _migrateV1List(
        decoded,
        previousRaw: previousRaw,
        epoch: epoch,
      );
    }
    if (decoded is Map<String, dynamic> &&
        decoded['schemaVersion'] == 2 &&
        decoded['accounts'] is List<dynamic>) {
      final tags = decoded['tags'];
      if (tags != null &&
          (tags is! List ||
              tags.any(
                (tag) =>
                    tag is! String || tag.trim().isEmpty || tag.length > 64,
              ))) {
        throw const FormatException('Invalid tag catalog.');
      }
      final parsed = (decoded['accounts'] as List<dynamic>)
          .map((value) {
            if (value is! Map<String, dynamic>) {
              throw const FormatException('Invalid account entry.');
            }
            return AuthenticatorAccount.fromJson(value);
          })
          .toList(growable: false);
      final accounts = parsed
          .where((account) => account.config is! LegacyConfig)
          .toList(growable: false);
      if (accounts.length != parsed.length) {
        final tagList = (tags as List?)?.cast<String>() ?? const <String>[];
        var encoded = _encodeEnvelope(accounts, tags: tagList);
        if (previousRaw.startsWith(AccountVaultCipher.prefix)) {
          final cipher = _vaultCipher!;
          await cipher.prepare(previousRaw);
          encoded = await cipher.encrypt(
            encoded,
            authenticated:
                cipher.envelope(previousRaw)['authenticated'] as bool,
          );
        }
        await _commit(encoded: encoded, epoch: epoch);
        _lastEncoded = encoded;
      }
      for (final account in accounts) {
        validateAccount(account);
      }
      _tagCatalog = TagNames.normalize(
        (tags as List?)?.cast<String>() ?? const [],
      );
      return accounts;
    }
    throw const FormatException('Secure account data is corrupted.');
  }

  Future<List<AuthenticatorAccount>> _migrateV1List(
    List<dynamic> decoded, {
    required String previousRaw,
    required int epoch,
  }) async {
    // 1-2. Decode with the old schema and map every account to TotpConfig.
    final migrated = decoded
        .map((value) {
          if (value is! Map<String, dynamic>) {
            throw const FormatException('Invalid account entry.');
          }
          final legacy = AuthAccount.fromJson(value);
          _validateLegacy(legacy);
          return AuthenticatorAccount(
            id: legacy.id,
            issuer: legacy.issuer,
            label: legacy.label,
            secret: legacy.secret,
            config: TotpConfig(
              algorithm: HashAlgorithm.fromWireName(legacy.algorithm),
              digits: legacy.digits,
              periodSeconds: legacy.period,
            ),
            deletedAt: legacy.deletedAt,
          );
        })
        .toList(growable: false);
    // 4. Validate all migrated objects before writing.
    for (final account in migrated) {
      validateAccount(account);
    }
    // 5. Write through the staged transactional path, preserving the
    // vault mode of the previous payload.
    var encoded = _encodeEnvelope(migrated);
    if (previousRaw.startsWith(AccountVaultCipher.prefix)) {
      if (_vaultCipher == null) {
        throw StateError('Account cipher is unavailable.');
      }
      await _vaultCipher.prepare(previousRaw);
      encoded = await _vaultCipher.encrypt(
        encoded,
        authenticated:
            _vaultCipher.envelope(previousRaw)['authenticated'] as bool,
      );
    }
    // Verify staging before replacing the recoverable primary payload.
    await _storage.write(key: _stagingKey, value: encoded);
    final written = await _storage.read(key: _stagingKey);
    _requireSession(epoch);
    if (written == null) {
      throw const FormatException('Secure account data is corrupted.');
    }
    final roundTrip = await _vaultCipher?.decrypt(written) ?? written;
    final verify = jsonDecode(roundTrip);
    if (verify is! Map<String, dynamic> ||
        verify['accounts'] is! List<dynamic>) {
      throw const FormatException('Secure account data is corrupted.');
    }
    final roundTripped = (verify['accounts'] as List<dynamic>)
        .map(
          (value) => AuthenticatorAccount.fromJson(
            Map<String, dynamic>.from(value as Map),
          ),
        )
        .toList(growable: false);
    if (!_semanticEqual(migrated, roundTripped)) {
      throw const FormatException('Secure account data is corrupted.');
    }
    _lastEncoded = encoded;
    _requireSession(epoch);
    await _commit(encoded: encoded, epoch: epoch);
    return migrated;
  }

  static bool _semanticEqual(
    List<AuthenticatorAccount> a,
    List<AuthenticatorAccount> b,
  ) {
    if (a.length != b.length) return false;
    final sortedA = [...a]..sort((x, y) => x.id.compareTo(y.id));
    final sortedB = [...b]..sort((x, y) => x.id.compareTo(y.id));
    for (var i = 0; i < sortedA.length; i++) {
      if (jsonEncode(sortedA[i].toJson()) != jsonEncode(sortedB[i].toJson())) {
        return false;
      }
    }
    return true;
  }

  void _validateLegacy(AuthAccount account) {
    if (account.id.isEmpty ||
        account.issuer.isEmpty ||
        account.label.isEmpty ||
        account.issuer.length > 128 ||
        account.label.length > 128 ||
        account.secret.length < 8 ||
        account.secret.length > 1024 ||
        !_base32Pattern.hasMatch(account.secret) ||
        (account.digits != 6 && account.digits != 8) ||
        account.period < 15 ||
        account.period > 300 ||
        !const {'SHA1', 'SHA256', 'SHA512'}.contains(
          account.algorithm.toUpperCase(),
        )) {
      throw const FormatException('Incomplete account entry.');
    }
  }

  /// Validates a v2 account. Throws [FormatException] when invalid.
  static void validateAccount(AuthenticatorAccount account) {
    if (account.id.isEmpty ||
        account.schemaVersion != 2 ||
        account.issuer.isEmpty ||
        account.label.isEmpty ||
        account.issuer.length > 128 ||
        account.label.length > 128) {
      throw const FormatException('Incomplete account entry.');
    }
    final config = account.config;
    switch (config) {
      case TotpConfig(:final digits, :final periodSeconds):
        _requireBase32(account.secret);
        _requireDigits(digits, max: 10);
        _requirePeriod(periodSeconds);
      case HotpConfig(:final digits, :final counter):
        _requireBase32(account.secret);
        _requireDigits(digits);
        if (counter < 0 || counter > 0x7FFFFFFFFFFFFFFF) {
          throw const FormatException('Incomplete account entry.');
        }
      case SteamConfig(:final periodSeconds):
        if (account.secret.isEmpty || account.secret.length > 1024) {
          throw const FormatException('Incomplete account entry.');
        }
        if (periodSeconds != 30) {
          throw const FormatException('Invalid Steam period.');
        }
        const SteamEngine().generate(
          sharedSecret: account.secret,
          now: DateTime.fromMillisecondsSinceEpoch(0),
        );
      case LegacyConfig():
        throw const FormatException('Unsupported legacy account.');
    }
  }

  static void _requireBase32(String secret) {
    if (secret.length < 8 ||
        secret.length > 1024 ||
        !_base32Pattern.hasMatch(secret)) {
      throw const FormatException('Incomplete account entry.');
    }
    try {
      final bytes = Base32Codec.decode(secret);
      bytes.fillRange(0, bytes.length, 0);
    } on FormatException {
      throw const FormatException('Incomplete account entry.');
    }
  }

  static void _requireDigits(int digits, {int max = 8}) {
    if (digits < 6 || digits > max) {
      throw const FormatException('Incomplete account entry.');
    }
  }

  static void _requirePeriod(int period) {
    if (period < 15 || period > 300) {
      throw const FormatException('Incomplete account entry.');
    }
  }
}
