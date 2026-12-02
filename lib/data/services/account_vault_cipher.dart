import 'dart:convert';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/crypto_compute.dart';
import 'package:authora/data/services/transfer_password_cipher.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AccountVaultCipher {
  AccountVaultCipher({
    required NativeInteractionTracker nativeInteractionTracker,
    FlutterSecureStorage? protectedStorage,
    FlutterSecureStorage? deviceStorage,
  }) : _tracker = nativeInteractionTracker,
       _protected =
           protectedStorage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions.biometric(
               storageNamespace: 'authly.authenticated_keys.v1',
               resetOnError: false,
               enforceBiometrics: true,
               requireBiometricsPerOperation: true,
               biometricPromptTitle: 'Unlock Authora',
             ),
             iOptions: IOSOptions(
               accountName: 'authly.authenticated_keys.v1',
               accessibility: KeychainAccessibility.unlocked_this_device,
               accessControlFlags: [AccessControlFlag.userPresence],
               useSecureEnclave: true,
             ),
             // macOS mirrors the iOS account layout on the legacy keychain,
             // which needs no Keychain Sharing entitlement. Access-control
             // flags are deliberately omitted: gating keychain items would
             // reintroduce the entitlement (and its provisioning
             // requirement). Instead SecurityService authenticates
             // explicitly before unwrapping vault keys on macOS.
             mOptions: MacOsOptions(
               accountName: 'authly.authenticated_keys.v1',
               accessibility: KeychainAccessibility.unlocked_this_device,
               usesDataProtectionKeychain: false,
             ),
           ),
       _device =
           deviceStorage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(
               storageNamespace: 'authly.device_keys.v1',
               resetOnError: false,
             ),
             iOptions: IOSOptions(
               accountName: 'authly.device_keys.v1',
               accessibility: KeychainAccessibility.unlocked_this_device,
             ),
             // Legacy keychain: no Keychain Sharing entitlement needed.
             mOptions: MacOsOptions(
               accountName: 'authly.device_keys.v1',
               accessibility: KeychainAccessibility.unlocked_this_device,
               usesDataProtectionKeychain: false,
             ),
           );

  static const prefix = 'authly-vault-v1:';
  final NativeInteractionTracker _tracker;
  final FlutterSecureStorage _protected;
  final FlutterSecureStorage _device;
  final _algorithm = AesGcm.with256bits();
  Uint8List? _key;
  String? _keyId;
  bool? _authenticated;
  int _epoch = 0;
  String? _password;
  static const _passwordKeyPrefix = 'tokn-password-key-v1:';

  void usePassword(String password) => _password = password;

  Future<String> encryptExport(
    String plaintext, {
    String? exportPassword,
  }) async {
    final password = exportPassword ?? _password;
    if (password == null || _key == null) {
      throw StateError('Unlock the vault with your password first.');
    }
    final epoch = _epoch;
    final result = await TransferPasswordCipher().encrypt(plaintext, password);
    if (epoch != _epoch) throw StateError('Account key access expired.');
    return result;
  }

  void clear() {
    _epoch++;
    _password = null;
    _key?.fillRange(0, _key!.length, 0);
    _key = null;
    _keyId = null;
    _authenticated = null;
  }

  Map<String, dynamic> envelope(String payload) {
    final decoded = jsonDecode(payload.substring(prefix.length));
    if (decoded is! Map<String, dynamic> ||
        decoded['authenticated'] is! bool ||
        decoded['keyId'] is! String ||
        !RegExp(r'^[a-f0-9]{32}$').hasMatch(decoded['keyId'] as String)) {
      throw const FormatException('Invalid encrypted account data.');
    }
    return decoded;
  }

  Future<Uint8List> _loadKey(Map<String, dynamic> data) async {
    final keyId = data['keyId'] as String;
    final authenticated = data['authenticated'] as bool;
    if (_key != null && keyId == _keyId && authenticated == _authenticated) {
      return _key!;
    }
    final epoch = _epoch;
    final storage = authenticated ? _protected : _device;
    final raw = await _tracker.run(() => storage.read(key: keyId));
    if (raw == null) {
      throw StateError('The account encryption key is unavailable.');
    }
    String encoded = raw;
    if (data['passwordProtected'] == true) {
      if (!raw.startsWith(_passwordKeyPrefix)) {
        throw StateError('Invalid vault key protection.');
      }
      final wrapped = raw.substring(_passwordKeyPrefix.length);
      if (_password == null) {
        throw StateError('Your vault password is required.');
      }
      encoded = await TransferPasswordCipher().decrypt(wrapped, _password!);
    } else if (raw.startsWith(_passwordKeyPrefix)) {
      throw StateError('Invalid vault key protection.');
    }
    final bytes = Uint8List.fromList(base64Decode(encoded));
    if (bytes.length != 32 || epoch != _epoch) {
      bytes.fillRange(0, bytes.length, 0);
      throw StateError('Account key access expired.');
    }
    _key?.fillRange(0, _key!.length, 0);
    _key = bytes;
    _keyId = keyId;
    _authenticated = authenticated;
    return bytes;
  }

  Future<void> prepare(String payload) async {
    if (payload.startsWith(prefix)) await _loadKey(envelope(payload));
  }

  /// Whether an encryption key is currently loaded in memory.
  bool get hasUnlockedKey => _key != null;

  Uint8List copyUnlockedKey(String payload) {
    if (_key == null || envelope(payload)['keyId'] != _keyId) {
      throw StateError('The vault is locked.');
    }
    return Uint8List.fromList(_key!);
  }

  Future<void> prepareDatabaseKey(String payload, Uint8List key) async {
    final data = envelope(payload);
    if (key.length != 32 || data['passwordProtected'] != true) {
      throw StateError('Invalid database key.');
    }
    _key?.fillRange(0, _key!.length, 0);
    _key = Uint8List.fromList(key);
    _keyId = data['keyId'] as String;
    _authenticated = data['authenticated'] as bool;
    try {
      await decrypt(payload);
    } catch (_) {
      clear();
      rethrow;
    }
  }

  Future<void> verifyExportPassword(String payload, String password) async {
    final epoch = _epoch;
    final data = envelope(payload);
    final raw = await _tracker.run(
      () => (data['authenticated'] == true ? _protected : _device).read(
        key: data['keyId'] as String,
      ),
    );
    if (raw == null || !raw.startsWith(_passwordKeyPrefix)) {
      throw StateError('Vault password slot is unavailable.');
    }
    final encoded = await TransferPasswordCipher().decrypt(
      raw.substring(_passwordKeyPrefix.length),
      password,
    );
    final bytes = Uint8List.fromList(base64Decode(encoded));
    try {
      var mismatch = bytes.length ^ (_key?.length ?? 0);
      for (var i = 0; i < bytes.length; i++) {
        mismatch |= bytes[i] ^ (i < (_key?.length ?? 0) ? _key![i] : 0);
      }
      if (mismatch != 0 || epoch != _epoch) {
        throw const FormatException('Incorrect vault password.');
      }
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  }

  // Compatibility only: migrate the previous encrypted password shortcut to
  // ordinary secure storage. New vaults never create this record.
  Future<String?> recoverLegacyPassword(String payload) async {
    if (!payload.startsWith(prefix)) return null;
    final data = envelope(payload);
    if (data['passwordProtected'] != true) return null;
    final epoch = _epoch;
    final id = data['keyId'] as String;
    final storage = data['authenticated'] == true ? _protected : _device;
    final raw = await _tracker.run(() => storage.read(key: id));
    if (raw == null || !raw.startsWith(_passwordKeyPrefix)) return null;
    final record = jsonDecode(
      raw.substring(_passwordKeyPrefix.length),
    ) as Map<String, dynamic>;
    final quick = record['deviceUnlock'];
    if (quick is! Map<String, dynamic>) return null;
    final key = base64Decode(quick['key'] as String);
    try {
      final result = await CryptoCompute.decrypt(
        SecretBox(
          base64Decode(quick['ciphertext'] as String),
          nonce: base64Decode(quick['nonce'] as String),
          mac: Mac(base64Decode(quick['mac'] as String)),
        ),
        key,
        'tokn-device-unlock-v1:$id',
      );
      if (epoch != _epoch) throw StateError('Account key access expired.');
      return result;
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  Future<void> removeLegacyDeviceUnlock(String payload) async {
    if (!payload.startsWith(prefix)) return;
    final data = envelope(payload);
    if (data['passwordProtected'] != true) return;
    final epoch = _epoch;
    final id = data['keyId'] as String;
    final storage = data['authenticated'] == true ? _protected : _device;
    final raw = await _tracker.run(() => storage.read(key: id));
    if (raw == null || !raw.startsWith(_passwordKeyPrefix)) {
      throw StateError('Vault key unavailable.');
    }
    final record = jsonDecode(
      raw.substring(_passwordKeyPrefix.length),
    ) as Map<String, dynamic>;
    if (!record.containsKey('deviceUnlock')) return;
    record.remove('deviceUnlock');
    if (epoch != _epoch) throw StateError('Account key access expired.');
    await _tracker.run(
      () => storage.write(
        key: id,
        value: '$_passwordKeyPrefix${jsonEncode(record)}',
      ),
    );
    if (epoch != _epoch) throw StateError('Account key access expired.');
  }

  Future<String> changeAuthentication(String payload, bool enabled) async {
    final data = envelope(payload);
    final previous = data['authenticated'] as bool;
    if (previous == enabled) return payload;
    final epoch = _epoch;
    final id = data['keyId'] as String;
    final source = previous ? _protected : _device;
    final target = enabled ? _protected : _device;
    final raw = await _tracker.run(() => source.read(key: id));
    if (raw == null) throw StateError('Vault key unavailable.');
    if (epoch != _epoch) throw StateError('Account key access expired.');
    await _tracker.run(() => target.write(key: id, value: raw));
    final verified =
        enabled && !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? await _tracker.run(() => target.containsKey(key: id))
        : await _tracker.run(() => target.read(key: id)) == raw;
    if (!verified || epoch != _epoch) {
      throw StateError('Account key verification failed.');
    }
    // Keep the original AES associated data; only key storage changes.
    data['cipherAuthenticated'] ??= previous;
    data['authenticated'] = enabled;
    if (_keyId == id) _authenticated = enabled;
    return '$prefix${jsonEncode(data)}';
  }

  /// Deletes the raw key entry named [keyId] from both key storages.
  ///
  /// Used only to discard a key whose encrypted database is confirmed missing.
  /// It never authenticates or prompts: the protected storage may refuse or
  /// require user presence, in which case that delete is skipped best-effort.
  Future<void> discardKey(String keyId) async {
    try {
      await _device.delete(key: keyId);
    } catch (_) {
      // Best effort: the database is already gone.
    }
    try {
      await _protected.delete(key: keyId);
    } catch (_) {
      // Best effort: an unusable protected namespace must not block recovery.
    }
  }

  Future<void> deleteObsoleteKey(
    String previousPayload,
    String currentPayload,
  ) async {
    if (!previousPayload.startsWith(prefix)) return;
    final previous = envelope(previousPayload);
    final current = envelope(currentPayload);
    if (previous['keyId'] == current['keyId'] &&
        previous['authenticated'] == current['authenticated']) {
      return;
    }
    final storage = previous['authenticated'] == true ? _protected : _device;
    await _tracker.run(() => storage.delete(key: previous['keyId'] as String));
  }

  Future<String> decrypt(String payload) async {
    if (!payload.startsWith(prefix)) return payload;
    return (await decryptMany([payload])).single;
  }

  Future<List<String>> decryptMany(
    List<String> payloads, {
    String? keyAccessPayload,
  }) async {
    if (payloads.isEmpty) return const [];
    final access = envelope(keyAccessPayload ?? payloads.first);
    final key = await _loadKey(access);
    final requests = payloads.map((payload) {
      final data = envelope(payload);
      if (data['keyId'] != access['keyId']) {
        throw const FormatException('Invalid account key.');
      }
      return (
        box: SecretBox(
          base64Decode(data['ciphertext'] as String),
          nonce: base64Decode(data['nonce'] as String),
          mac: Mac(base64Decode(data['mac'] as String)),
        ),
        aad:
            "${data['keyId']}:${data['cipherAuthenticated'] ?? data['authenticated']}",
      );
    }).toList();
    final epoch = _epoch;
    final result = await CryptoCompute.decryptBatch(requests, key);
    if (epoch != _epoch) throw StateError('Account key access expired.');
    return result;
  }

  Future<String> encrypt(
    String plaintext, {
    required bool authenticated,
    bool rotate = false,
  }) async => (await encryptMany(
    [plaintext],
    authenticated: authenticated,
    rotate: rotate,
  )).single;

  Future<List<String>> encryptMany(
    List<String> plaintexts, {
    required bool authenticated,
    bool rotate = false,
  }) async {
    if (plaintexts.isEmpty) return const [];
    if (rotate || _key == null || _authenticated != authenticated) {
      final key = await _algorithm.newSecretKey();
      final bytes = Uint8List.fromList(await key.extractBytes());
      key.destroy();
      final idBytes = _algorithm.newNonce();
      // A separate random identifier prevents a failed migration overwriting a live key.
      final id = [
        ...idBytes,
        ..._algorithm.newNonce(),
      ].take(16).map((v) => v.toRadixString(16).padLeft(2, '0')).join();
      final storage = authenticated ? _protected : _device;
      final epoch = _epoch;
      final password = _password;
      final storedKey = password == null
          ? base64Encode(bytes)
          : '$_passwordKeyPrefix${await TransferPasswordCipher().encrypt(base64Encode(bytes), password)}';
      if (epoch != _epoch) {
        bytes.fillRange(0, bytes.length, 0);
        throw StateError('Account key access expired.');
      }
      await _tracker.run(
        () => storage.write(key: id, value: storedKey),
      );
      // An Android protected write is already a cryptographic authentication
      // operation. Reading it immediately would challenge the user a second
      // time. Confirm persistence without unwrapping the key again.
      final bool verified;
      if (authenticated &&
          !kIsWeb &&
          defaultTargetPlatform == TargetPlatform.android) {
        verified = await _tracker.run(() => storage.containsKey(key: id));
      } else {
        verified = await _tracker.run(() => storage.read(key: id)) == storedKey;
      }
      if (!verified || epoch != _epoch) {
        bytes.fillRange(0, bytes.length, 0);
        throw StateError('Account key verification failed.');
      }
      _key?.fillRange(0, _key!.length, 0);
      _key = bytes;
      _keyId = id;
      _authenticated = authenticated;
    }
    final epoch = _epoch;
    final keyId = _keyId;
    final passwordProtected = _password != null;
    final boxes = await CryptoCompute.encryptBatch(
      plaintexts
          .map(
            (plaintext) => (plaintext: plaintext, aad: '$keyId:$authenticated'),
          )
          .toList(),
      _key!,
    );
    if (epoch != _epoch) throw StateError('Account key access expired.');
    return boxes
        .map(
          (box) =>
              '$prefix${jsonEncode({'keyId': keyId, 'authenticated': authenticated, if (passwordProtected) 'passwordProtected': true, 'nonce': base64Encode(box.nonce), 'ciphertext': base64Encode(box.cipherText), 'mac': base64Encode(box.mac.bytes)})}',
        )
        .toList();
  }
}
