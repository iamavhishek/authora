import 'dart:async';
import 'dart:convert';

import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_payload_storage.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:auth_app/data/services/otp/motp_engine.dart';
import 'package:auth_app/data/services/otp/steam_engine.dart';
import 'package:auth_app/data/services/otp/yaotp_engine.dart';
import 'package:auth_app/data/services/transfer_password_cipher.dart';
import 'package:auth_app/domain/models/auth_account.dart';
import 'package:auth_app/domain/models/authenticator_account.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:auth_app/domain/models/tag_names.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureAccountStore {
  SecureAccountStore(
    this._accessGuard, {
    FlutterSecureStorage? storage,
    AccountPayloadStorage? payloadStorage,
    AccountVaultCipher? vaultCipher,
  }) : _storage =
           payloadStorage ??
           (storage != null
               ? SecureStorageAccountPayloads(storage)
               : DriftAccountPayloadStorage(legacy: legacyStorage)),
       _vaultCipher = vaultCipher {
    _accessGuard.addLockListener(() => _tagCatalog = const []);
    if (vaultCipher != null) _accessGuard.addLockListener(vaultCipher.clear);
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
    return await _storage.read(key: 'authly.accounts.vault.authenticated') ==
        'true';
  }

  Future<bool> requiresPassword() async {
    final pending = await _storage.read(key: _pendingKey) == 'true';
    final payload = await _storage.read(
      key: pending ? _stagingKey : _accountsKey,
    );
    return payload != null &&
        payload.startsWith(AccountVaultCipher.prefix) &&
        _vaultCipher?.envelope(payload)['passwordProtected'] == true;
  }

  Future<bool?> passwordProtectionStatus() async {
    final value = await _storage.read(key: 'tokn.vault.password_protected');
    return value == null ? null : value == 'true';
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
    } catch (_) {
      _vaultCipher.clear();
      rethrow;
    }
  });

  Future<String> encryptExport(String plaintext) => _serialize(() async {
    _accessGuard.requireUnlocked();
    if (_vaultCipher == null || !await requiresPassword()) {
      throw StateError('Set up your vault password first.');
    }
    final epoch = accessEpoch;
    final encrypted = await _vaultCipher.encryptExport(plaintext);
    _requireSession(epoch);
    return encrypted;
  });

  Future<void> prepareUnlock({String? password}) async {
    // An unlock must unwrap the OS-protected key, never reuse a cached key.
    _vaultCipher?.clear();
    if (password != null) _vaultCipher?.usePassword(password);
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
        final payload = await _storage.read(key: _accountsKey);
        if (payload != null && _vaultCipher != null) {
          await _vaultCipher.removeLegacyDeviceUnlock(payload);
          _requireSession(expectedEpoch);
        }
      });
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

  Future<List<AuthenticatorAccount>> _readInternal() async {
    _accessGuard.requireUnlocked();
    final epoch = _accessGuard.epoch;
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
    try {
      final plaintext = await _vaultCipher?.decrypt(raw) ?? raw;
      final accounts = await _decodeMaybeMigrate(
        plaintext,
        previousRaw: raw,
        epoch: epoch,
      );
      _requireSession(epoch);
      _accessGuard.requireUnlocked();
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
    var encoded = _encodeEnvelope(accounts, tags: catalog);
    final primary = await _storage.read(key: _accountsKey);
    _requireSession(epoch);
    if (primary != null && primary.startsWith(AccountVaultCipher.prefix)) {
      if (_vaultCipher == null) {
        throw StateError('Account cipher is unavailable.');
      }
      await _vaultCipher.prepare(primary);
      encoded = await _vaultCipher.encrypt(
        encoded,
        authenticated: _vaultCipher.envelope(primary)['authenticated'] as bool,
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
      final accounts = (decoded['accounts'] as List<dynamic>)
          .map((value) {
            if (value is! Map<String, dynamic>) {
              throw const FormatException('Invalid account entry.');
            }
            final account = AuthenticatorAccount.fromJson(value);
            validateAccount(account);
            return account;
          })
          .toList(growable: false);
      _lastEncoded = null;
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
    final storedPin = account.storedPin;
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
      case MotpConfig(:final periodSeconds):
        try {
          MotpEngine.validateInitSecret(account.secret);
        } on FormatException {
          throw const FormatException('Incomplete account entry.');
        }
        if (periodSeconds != 10) {
          throw const FormatException('Incomplete account entry.');
        }
      case YaotpConfig(:final pinLength):
        if (config.periodSeconds != 30) {
          throw const FormatException('Invalid Yandex period.');
        }
        if (pinLength < 4 || pinLength > 16) {
          throw const FormatException('Incomplete account entry.');
        }
        try {
          final payload = YaotpPayload.parse(account.secret);
          try {
            if (payload.pinLength != 0 && payload.pinLength != pinLength) {
              throw const FormatException('Incomplete account entry.');
            }
          } finally {
            payload.dispose();
          }
        } on FormatException {
          throw const FormatException('Incomplete account entry.');
        }
    }
    // A stored PIN is equivalent to another secret: allowed only for the
    // legacy PIN-based kinds and never longer than 16 digits.
    if (storedPin != null) {
      if (config is! MotpConfig && config is! YaotpConfig) {
        throw const FormatException('Incomplete account entry.');
      }
      if (!RegExp(r'^\d{4,16}$').hasMatch(storedPin)) {
        throw const FormatException('Incomplete account entry.');
      }
      if (config is YaotpConfig && storedPin.length != config.pinLength) {
        throw const FormatException('Incomplete account entry.');
      }
      if (config is MotpConfig) {
        try {
          MotpEngine.validatePin(storedPin);
        } on FormatException {
          throw const FormatException('Incomplete account entry.');
        }
      }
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
