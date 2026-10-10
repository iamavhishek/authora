import 'dart:convert';

import 'package:auth_app/data/services/transfer_password_cipher.dart';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

import 'package:auth_app/core/security/native_interaction_tracker.dart';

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
               biometricPromptTitle: 'Unlock Tokn',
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
  bool _deviceUnlockEnabled = true;
  void allowDeviceUnlock(bool enabled) => _deviceUnlockEnabled = enabled;
  static const _passwordKeyPrefix = 'tokn-password-key-v1:';

  void usePassword(String password) => _password = password;

  Future<String> encryptExport(String plaintext) async {
    final password = _password;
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

  Future<String> _withDeviceUnlock(
    String wrapped,
    Uint8List key,
    String password,
    String keyId,
  ) async {
    final secretKey = SecretKeyData(
      Uint8List.fromList(key),
      overwriteWhenDestroyed: true,
    );
    final plaintext = utf8.encode(password);
    try {
      final box = await _algorithm.encrypt(
        plaintext,
        secretKey: secretKey,
        aad: utf8.encode('tokn-device-unlock-v1:$keyId'),
      );
      final record = jsonDecode(
        wrapped.substring(_passwordKeyPrefix.length),
      ) as Map<String, dynamic>;
      record['deviceUnlock'] = {
        'key': base64Encode(key),
        'nonce': base64Encode(box.nonce),
        'ciphertext': base64Encode(box.cipherText),
        'mac': base64Encode(box.mac.bytes),
      };
      return '$_passwordKeyPrefix${jsonEncode(record)}';
    } finally {
      plaintext.fillRange(0, plaintext.length, 0);
      secretKey.destroy();
    }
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
    String? restoredPassword;
    if (data['passwordProtected'] == true) {
      if (!raw.startsWith(_passwordKeyPrefix)) {
        throw StateError('Invalid vault key protection.');
      }
      final wrapped = raw.substring(_passwordKeyPrefix.length);
      final record = jsonDecode(wrapped) as Map<String, dynamic>;
      if (_password != null) {
        encoded = await TransferPasswordCipher().decrypt(wrapped, _password!);
        if (_deviceUnlockEnabled && record['deviceUnlock'] == null) {
          final updated = await _withDeviceUnlock(
            raw,
            base64Decode(encoded),
            _password!,
            keyId,
          );
          if (epoch != _epoch) throw StateError('Account key access expired.');
          await _tracker.run(() => storage.write(key: keyId, value: updated));
        }
      } else {
        // Device authentication protects this read when enabled.
        final quick = record['deviceUnlock'];
        if (!_deviceUnlockEnabled || quick is! Map<String, dynamic>) {
          throw StateError('Your vault password is required.');
        }
        encoded = quick['key'] as String;
        final keyBytes = Uint8List.fromList(base64Decode(encoded));
        if (keyBytes.length != 32) throw StateError('Invalid vault key.');
        final secretKey = SecretKeyData(keyBytes, overwriteWhenDestroyed: true);
        try {
          final passwordBytes = await _algorithm.decrypt(
            SecretBox(
              base64Decode(quick['ciphertext'] as String),
              nonce: base64Decode(quick['nonce'] as String),
              mac: Mac(base64Decode(quick['mac'] as String)),
            ),
            secretKey: secretKey,
            aad: utf8.encode('tokn-device-unlock-v1:$keyId'),
          );
          try {
            restoredPassword = utf8.decode(passwordBytes);
          } finally {
            passwordBytes.fillRange(0, passwordBytes.length, 0);
          }
        } finally {
          secretKey.destroy();
        }
      }
    } else if (raw.startsWith(_passwordKeyPrefix)) {
      throw StateError('Invalid vault key protection.');
    }
    final bytes = Uint8List.fromList(base64Decode(encoded));
    if (bytes.length != 32 || epoch != _epoch) {
      bytes.fillRange(0, bytes.length, 0);
      throw StateError('Account key access expired.');
    }
    if (restoredPassword != null) _password = restoredPassword;
    _key?.fillRange(0, _key!.length, 0);
    _key = bytes;
    _keyId = keyId;
    _authenticated = authenticated;
    return bytes;
  }

  Future<void> setDeviceUnlock(
    String payload,
    bool enabled, {
    String? password,
  }) async {
    final data = envelope(payload);
    if (data['authenticated'] != true || data['passwordProtected'] != true) {
      throw StateError(
        'Enable device authentication and create a vault password first.',
      );
    }
    final epoch = _epoch;
    final keyId = data['keyId'] as String;
    final raw = await _tracker.run(() => _protected.read(key: keyId));
    if (raw == null || !raw.startsWith(_passwordKeyPrefix)) {
      throw StateError('Vault key unavailable.');
    }
    String updated;
    Uint8List? verifiedKey;
    if (enabled) {
      if (password == null) {
        throw const FormatException('Password does not match.');
      }
      try {
        verifiedKey = Uint8List.fromList(
          base64Decode(
            await TransferPasswordCipher().decrypt(
              raw.substring(_passwordKeyPrefix.length),
              password,
            ),
          ),
        );
        if (verifiedKey.length != 32) throw const FormatException();
        final secretKey = SecretKeyData(
          Uint8List.fromList(verifiedKey),
          overwriteWhenDestroyed: true,
        );
        try {
          final plaintext = await _algorithm.decrypt(
            SecretBox(
              base64Decode(data['ciphertext'] as String),
              nonce: base64Decode(data['nonce'] as String),
              mac: Mac(base64Decode(data['mac'] as String)),
            ),
            secretKey: secretKey,
            aad: utf8.encode('$keyId:true'),
          );
          plaintext.fillRange(0, plaintext.length, 0);
        } finally {
          secretKey.destroy();
        }
      } catch (_) {
        verifiedKey?.fillRange(0, verifiedKey.length, 0);
        throw const FormatException('Password does not match.');
      }
      try {
        updated = await _withDeviceUnlock(raw, verifiedKey, password, keyId);
      } finally {
        verifiedKey.fillRange(0, verifiedKey.length, 0);
      }
    } else {
      final record = jsonDecode(
        raw.substring(_passwordKeyPrefix.length),
      ) as Map<String, dynamic>;
      record.remove('deviceUnlock');
      updated = '$_passwordKeyPrefix${jsonEncode(record)}';
    }
    if (epoch != _epoch) throw StateError('Account key access expired.');
    await _tracker.run(() => _protected.write(key: keyId, value: updated));
    if (epoch != _epoch) throw StateError('Account key access expired.');
    _deviceUnlockEnabled = enabled;
  }

  Future<void> prepare(String payload) async {
    if (payload.startsWith(prefix)) await _loadKey(envelope(payload));
  }

  Future<void> deleteObsoleteKey(
    String previousPayload,
    String currentPayload,
  ) async {
    if (!previousPayload.startsWith(prefix)) return;
    final previous = envelope(previousPayload);
    final current = envelope(currentPayload);
    if (previous['keyId'] == current['keyId']) return;
    final storage = previous['authenticated'] == true ? _protected : _device;
    await _tracker.run(() => storage.delete(key: previous['keyId'] as String));
  }

  Future<String> decrypt(String payload) async {
    if (!payload.startsWith(prefix)) return payload;
    final data = envelope(payload);
    final key = await _loadKey(data);
    final box = SecretBox(
      base64Decode(data['ciphertext'] as String),
      nonce: base64Decode(data['nonce'] as String),
      mac: Mac(base64Decode(data['mac'] as String)),
    );
    final secretKey = SecretKeyData(
      Uint8List.fromList(key),
      overwriteWhenDestroyed: true,
    );
    final List<int> bytes;
    try {
      bytes = await _algorithm.decrypt(
        box,
        secretKey: secretKey,
        aad: utf8.encode('${data['keyId']}:${data['authenticated']}'),
      );
    } finally {
      secretKey.destroy();
    }
    try {
      return utf8.decode(bytes);
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  }

  Future<String> encrypt(
    String plaintext, {
    required bool authenticated,
    bool rotate = false,
  }) async {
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
      var storedKey = password == null
          ? base64Encode(bytes)
          : '$_passwordKeyPrefix${await TransferPasswordCipher().encrypt(base64Encode(bytes), password)}';
      if (epoch != _epoch) {
        bytes.fillRange(0, bytes.length, 0);
        throw StateError('Account key access expired.');
      }
      if (_deviceUnlockEnabled && password != null) {
        storedKey = await _withDeviceUnlock(storedKey, bytes, password, id);
        if (epoch != _epoch) {
          bytes.fillRange(0, bytes.length, 0);
          throw StateError('Account key access expired.');
        }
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
    final bytes = utf8.encode(plaintext);
    final secretKey = SecretKeyData(
      Uint8List.fromList(_key!),
      overwriteWhenDestroyed: true,
    );
    final SecretBox box;
    try {
      box = await _algorithm.encrypt(
        bytes,
        secretKey: secretKey,
        aad: utf8.encode('$_keyId:$authenticated'),
      );
    } finally {
      bytes.fillRange(0, bytes.length, 0);
      secretKey.destroy();
    }
    return '$prefix${jsonEncode({'keyId': _keyId, 'authenticated': authenticated, if (_password != null) 'passwordProtected': true, 'nonce': base64Encode(box.nonce), 'ciphertext': base64Encode(box.cipherText), 'mac': base64Encode(box.mac.bytes)})}';
  }
}
