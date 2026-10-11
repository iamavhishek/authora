import 'dart:convert';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/password_key_derivation.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

enum RememberedUnlock { device, pin, biometric }

/// Stores convenience credentials using the selected storage protection.
class RememberedVaultPassword {
  RememberedVaultPassword(
    this.storage,
    this.tracker, {
    FlutterSecureStorage? protectedStorage,
  }) : protectedStorage =
           protectedStorage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions.biometric(
               storageNamespace: 'tokn.remembered.biometric.v2',
               resetOnError: false,
               enforceBiometrics: true,
               requireBiometricsPerOperation: true,
               biometricType: AndroidBiometricType.strongBiometricOnly,
               biometricPromptTitle: 'Unlock Tokn',
             ),
             iOptions: IOSOptions(
               accountName: 'tokn.remembered.biometric.v2',
               accessibility: KeychainAccessibility.unlocked_this_device,
               accessControlFlags: [AccessControlFlag.userPresence],
               useSecureEnclave: true,
             ),
           );

  static const legacyKey = 'tokn.vault_password.v1';
  static const recordKey = 'tokn.vault_password.v2';
  final FlutterSecureStorage storage;
  final FlutterSecureStorage protectedStorage;
  final NativeInteractionTracker tracker;
  final _cipher = AesGcm.with256bits();
  static bool get supportsBiometricProtection =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<bool> hasRecord() async => await storage.read(key: recordKey) != null;

  Future<bool> needsPinMigration() async {
    final raw = await storage.read(key: recordKey);
    if (raw == null) return false;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return data['mode'] == RememberedUnlock.pin.name &&
        data['password'] == null;
  }

  Future<bool> hasProtectedBiometricRecord() async {
    if (!supportsBiometricProtection) return false;
    final raw = await storage.read(key: recordKey);
    if (raw == null) return false;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return data['mode'] == RememberedUnlock.biometric.name;
  }

  Future<String?> read(RememberedUnlock mode, {String? pin}) async {
    final raw = await storage.read(key: recordKey);
    if (raw == null) return null;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    if (data['mode'] != mode.name &&
        !(mode == RememberedUnlock.pin && data['pinFallback'] == true)) {
      return null;
    }
    if (mode == RememberedUnlock.biometric) {
      if (!supportsBiometricProtection) return null;
      return tracker.run(() => protectedStorage.read(key: recordKey));
    }
    if (data['password'] is String) return data['password'] as String;
    if (mode != RememberedUnlock.pin) {
      throw const FormatException('Invalid remembered unlock credential.');
    }
    // Compatibility only: unwrap an older PIN-encrypted record once.
    // New PIN records rely on secure storage and the app PIN verifier.
    if (pin == null || !RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw StateError('Verify your app PIN first.');
    }
    final key = await PasswordKeyDerivation.derive(
      pin,
      base64Decode(data['salt'] as String),
      600000,
    );
    try {
      final bytes = Uint8List.fromList(
        await _cipher.decrypt(
          SecretBox(
            base64Decode(data['ciphertext'] as String),
            nonce: base64Decode(data['nonce'] as String),
            mac: Mac(base64Decode(data['mac'] as String)),
          ),
          secretKey: key,
          aad: utf8.encode('tokn.remembered.pin.v2'),
        ),
      );
      try {
        return utf8.decode(bytes);
      } finally {
        bytes.fillRange(0, bytes.length, 0);
      }
    } finally {
      key.destroy();
    }
  }

  Future<void> write(
    String password,
    RememberedUnlock mode, {
    bool pinFallback = false,
  }) async {
    final data = <String, dynamic>{'mode': mode.name};
    if (mode == RememberedUnlock.biometric && pinFallback) {
      data['pinFallback'] = true;
      data['password'] = password;
    }
    if (mode == RememberedUnlock.biometric) {
      if (supportsBiometricProtection) {
        await tracker.run(
          () => protectedStorage.write(key: recordKey, value: password),
        );
        // Android's write already authenticates the cryptographic operation.
        // Verify persistence without another authentication-bound read.
        final verified = defaultTargetPlatform == TargetPlatform.android
            ? await tracker.run(
                () => protectedStorage.containsKey(key: recordKey),
              )
            : await tracker.run(() => protectedStorage.read(key: recordKey)) ==
                  password;
        if (!verified) {
          throw StateError('Protected unlock verification failed.');
        }
      }
      // Unsupported platforms deliberately retain no convenience password.
    } else {
      data['password'] = password;
    }
    final encoded = jsonEncode(data);
    await storage.write(key: recordKey, value: encoded);
    if (await storage.read(key: recordKey) != encoded) {
      throw StateError('Remembered unlock verification failed.');
    }
    await storage.delete(key: legacyKey);
    if (mode != RememberedUnlock.biometric && supportsBiometricProtection) {
      await tracker.run(() => protectedStorage.delete(key: recordKey));
    }
  }
}
