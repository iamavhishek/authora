import 'dart:convert';
import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:auth_app/data/services/account_access_guard.dart';
import 'package:auth_app/data/services/account_vault_cipher.dart';
import 'package:auth_app/domain/models/auth_account.dart';

class SecureAccountStore {
  SecureAccountStore(
    this._accessGuard, {
    FlutterSecureStorage? storage,
    AccountVaultCipher? vaultCipher,
  }) : _storage =
           storage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(
               resetOnError: false,
               migrateWithBackup: true,
             ),
             iOptions: IOSOptions(
               accessibility: KeychainAccessibility.unlocked_this_device,
               useSecureEnclave: true,
             ),
           ),
       _vaultCipher = vaultCipher {
    if (vaultCipher != null) _accessGuard.addLockListener(vaultCipher.clear);
  }
  static const _accountsKey = 'authly.accounts.v1';
  static const _stagingKey = 'authly.accounts.v1.staging';
  static const _pendingKey = 'authly.accounts.v1.pending';
  static final RegExp _base32Pattern = RegExp(r'^[A-Z2-7]+=*$');
  final AccountAccessGuard _accessGuard;
  final FlutterSecureStorage _storage;
  final AccountVaultCipher? _vaultCipher;
  Future<void> _writes = Future<void>.value();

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

  Future<void> prepareUnlock() async {
    // An unlock must unwrap the OS-protected key, never reuse a cached key.
    _vaultCipher?.clear();
    final pending = await _storage.read(key: _pendingKey) == 'true';
    final payload = await _storage.read(
      key: pending ? _stagingKey : _accountsKey,
    );
    if (payload == null ||
        !payload.startsWith(AccountVaultCipher.prefix) ||
        _vaultCipher == null ||
        _vaultCipher.envelope(payload)['authenticated'] != true) {
      throw StateError('The authenticated vault is unavailable.');
    }
    await _vaultCipher.prepare(payload);
  }

  void clearVaultKey() => _accessGuard.lock();

  int get accessEpoch => _accessGuard.epoch;

  Future<void> migrateAfterAuthentication(int expectedEpoch) async {
    if (expectedEpoch != _accessGuard.epoch) {
      throw StateError('Account authentication session expired.');
    }
    _accessGuard.unlock();
    try {
      await setAuthenticationRequired(true);
    } catch (_) {
      _accessGuard.lock();
      rethrow;
    }
  }

  Future<void> setAuthenticationRequired(bool enabled) =>
      _serialize(() => _changeAuthenticationRequired(enabled));

  Future<void> _changeAuthenticationRequired(bool enabled) async {
    if (_vaultCipher == null) {
      throw StateError('Authenticated storage is unavailable.');
    }
    final epoch = _accessGuard.epoch;
    final accounts = await _read();
    final previous = await _storage.read(key: _accountsKey);
    _requireSession(epoch);
    final plaintext = jsonEncode(accounts.map((a) => a.toJson()).toList());
    final encrypted = await _vaultCipher.encrypt(
      plaintext,
      authenticated: enabled,
      rotate: true,
    );
    if (await _vaultCipher.decrypt(encrypted) != plaintext) {
      throw StateError('Account migration verification failed.');
    }
    _requireSession(epoch);
    await _commit(encrypted, epoch);
    if (previous != null) {
      await _vaultCipher.deleteObsoleteKey(previous, encrypted);
    }
  }

  Future<List<AuthAccount>> read() => _serialize(_read);

  Future<List<AuthAccount>> _read() async {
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
      return const [];
    }
    try {
      final accounts = _decode(await _vaultCipher?.decrypt(raw) ?? raw);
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

  Future<void> write(List<AuthAccount> accounts) =>
      _serialize(() => _write(accounts));

  Future<void> _write(List<AuthAccount> accounts) async {
    _accessGuard.requireUnlocked();
    final epoch = _accessGuard.epoch;
    var encoded = jsonEncode(accounts.map((a) => a.toJson()).toList());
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
    await _commit(encoded, epoch);
  }

  Future<void> _commit(String encoded, int epoch) async {
    _requireSession(epoch);
    await _storage.write(key: _stagingKey, value: encoded);
    await _storage.write(key: _pendingKey, value: 'true');
    _requireSession(epoch);
    if (encoded.startsWith(AccountVaultCipher.prefix)) {
      await _storage.write(
        key: 'authly.accounts.vault.authenticated',
        value: _vaultCipher!.envelope(encoded)['authenticated'].toString(),
      );
      _requireSession(epoch);
    }
    await _storage.write(key: _accountsKey, value: encoded);
    await _storage.delete(key: _pendingKey);
    await _storage.delete(key: _stagingKey);
  }

  Future<List<AuthAccount>> _recoverStagedAccounts({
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
      final accounts = _decode(await _vaultCipher?.decrypt(staged) ?? staged);
      _requireSession(epoch);
      _accessGuard.requireUnlocked();
      await _storage.write(key: _accountsKey, value: staged);
      await _storage.delete(key: _pendingKey);
      await _storage.delete(key: _stagingKey);
      _requireSession(epoch);
      return accounts;
    } on FormatException {
      throw const FormatException('Secure account data is corrupted.');
    }
  }

  List<AuthAccount> _decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) {
        throw const FormatException('Account data must be a list.');
      }
      return decoded
          .map((value) {
            if (value is! Map<String, dynamic>) {
              throw const FormatException('Invalid account entry.');
            }
            final account = AuthAccount.fromJson(value);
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
            return account;
          })
          .toList(growable: false);
    } on FormatException {
      rethrow;
    } catch (_) {
      throw const FormatException('Secure account data is corrupted.');
    }
  }
}
