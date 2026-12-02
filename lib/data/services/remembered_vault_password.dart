import 'dart:convert';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/crypto_compute.dart';
import 'package:authora/data/services/password_key_derivation.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

enum RememberedUnlock { device, pin, biometric }

/// Stores convenience credentials using the selected storage protection.
class RememberedVaultPassword {
  RememberedVaultPassword(
    this.storage,
    this.tracker, {
    FlutterSecureStorage? protectedStorage,
    FlutterSecureStorage? protectedResetStorage,
    FlutterSecureStorage? legacyProtectedStorage,
    FlutterSecureStorage? legacyProtectedResetStorage,
    LocalAuthentication? localAuthentication,
    this.canUseProtectedCredential = defaultCanUseProtectedCredential,
  }) : _localAuthentication = localAuthentication ?? LocalAuthentication(),
       protectedStorage = protectedStorage ?? _buildProtectedStorage(),
       protectedResetStorage =
           protectedResetStorage ?? _buildProtectedStorage(),
       legacyProtectedStorage =
           legacyProtectedStorage ?? _buildLegacyProtectedStorage(),
       legacyProtectedResetStorage =
           legacyProtectedResetStorage ?? _buildLegacyProtectedStorage();

  /// Builds the device-auth protected convenience-credential store.
  ///
  /// This store only holds a disposable copy of the unlock credential: losing
  /// it costs one vault-password entry, never account data. So an unreadable
  /// store is wiped and recreated (`resetOnError`) and never "migrated": when
  /// Android deletes the Keystore key (for example the screen lock is removed
  /// and added again) the old wrapped key can no longer be decrypted, and the
  /// plugin's biometric migration would then prompt repeatedly and still fail.
  /// The plugin caches one native instance per namespace/prefix and ignores
  /// later options, so the normal and reset variants use identical options.
  static FlutterSecureStorage _buildProtectedStorage() =>
      const FlutterSecureStorage(
        aOptions: AndroidOptions.biometric(
          storageNamespace: protectedStorageNamespace,
          // resetOnError is the plugin default (true): wipe and recreate.
          migrateOnAlgorithmChange: false,
          enforceBiometrics: true,
          requireBiometricsPerOperation: true,
          // Explicit for clarity even though it is the plugin default.
          // ignore: avoid_redundant_argument_values
          biometricType: AndroidBiometricType.biometricOrDeviceCredential,
          biometricPromptTitle: 'Unlock Authora',
        ),
        iOptions: IOSOptions(
          accountName: protectedStorageNamespace,
          accessibility: KeychainAccessibility.unlocked_this_device,
          accessControlFlags: [AccessControlFlag.userPresence],
          useSecureEnclave: true,
        ),
      );

  /// Builds the legacy strong-biometric store. Existing records without a
  /// `store` field keep reading from this namespace with these exact options:
  /// Keystore authentication parameters are fixed when a key is generated, so
  /// they cannot be reconfigured in place.
  static FlutterSecureStorage _buildLegacyProtectedStorage() =>
      const FlutterSecureStorage(
        aOptions: AndroidOptions.biometric(
          storageNamespace: legacyProtectedStorageNamespace,
          // resetOnError is the plugin default (true): wipe and recreate.
          migrateOnAlgorithmChange: false,
          enforceBiometrics: true,
          requireBiometricsPerOperation: true,
          biometricType: AndroidBiometricType.strongBiometricOnly,
          biometricPromptTitle: 'Unlock Authora',
        ),
        iOptions: IOSOptions(
          accountName: legacyProtectedStorageNamespace,
          accessibility: KeychainAccessibility.unlocked_this_device,
          accessControlFlags: [AccessControlFlag.userPresence],
          useSecureEnclave: true,
        ),
      );

  static const protectedStorageNamespace = 'tokn.remembered.device_auth.v3';
  static const legacyProtectedStorageNamespace = 'tokn.remembered.biometric.v2';

  /// Record marker for a credential stored in [protectedStorage].
  static const protectedStoreValue = 'v3';

  /// Record marker for a phone that cannot hold a reusable protected
  /// credential: unlock relies on the OS screen-lock gate instead.
  static const noneStoreValue = 'none';
  static const legacyKey = 'tokn.vault_password.v1';
  static const recordKey = 'tokn.vault_password.v2';
  static const _securityChannel = MethodChannel('authly/security');

  /// Default capability probe. Android cannot use device credentials for
  /// these Keystore keys before API 30 and needs a strong biometric on API
  /// 28-29; elsewhere user-presence protection already accepts the passcode.
  static Future<bool> defaultCanUseProtectedCredential() async {
    if (kIsWeb) return false;
    if (defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _securityChannel.invokeMethod<bool>(
            'canUseProtectedCredential',
          ) ??
          false;
    } on MissingPluginException {
      return true;
    } catch (_) {
      return false;
    }
  }

  final FlutterSecureStorage storage;
  final FlutterSecureStorage protectedStorage;

  /// Used only by [reset] to recover a protected namespace whose Keystore key
  /// can no longer be unlocked. Never used to read or write the credential.
  final FlutterSecureStorage protectedResetStorage;

  /// Legacy strong-biometric namespace, read only for records written before
  /// [protectedStorageNamespace] existed.
  final FlutterSecureStorage legacyProtectedStorage;

  /// Used only by [reset] for the legacy namespace.
  final FlutterSecureStorage legacyProtectedResetStorage;

  final NativeInteractionTracker tracker;
  final LocalAuthentication _localAuthentication;
  final Future<bool> Function() canUseProtectedCredential;

  /// Removes any stale convenience credential, including a protected record
  /// whose key the OS has invalidated. Each namespace is wiped through a
  /// separate storage instance whose options match that namespace, so this
  /// also works when every normal call on the store fails during plugin
  /// initialization.
  Future<void> reset() async {
    await storage.delete(key: recordKey);
    await storage.delete(key: legacyKey);
    if (!supportsBiometricProtection) return;
    try {
      await tracker.run(() => protectedResetStorage.deleteAll());
    } catch (_) {
      // A broken protected namespace must never block password recovery.
    }
    try {
      await tracker.run(() => legacyProtectedResetStorage.deleteAll());
    } catch (_) {
      // The legacy namespace is best effort as well.
    }
  }

  Future<bool> canRemember() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return true;
    try {
      return await _localAuthentication.isDeviceSupported();
    } on Exception {
      return false;
    }
  }

  Future<bool> canRememberFor(RememberedUnlock mode) async =>
      mode == RememberedUnlock.pin || await canRemember();

  static bool get supportsBiometricProtection =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  /// Whether [write] performs a protected write that itself authenticates the
  /// user. On Android a Keystore write bound to the device credential is
  /// already a crypto-authenticated operation; elsewhere user presence only
  /// guards the read, so callers must still run their own challenge.
  Future<bool> writeAuthenticates() async =>
      defaultTargetPlatform == TargetPlatform.android &&
      await canUseProtectedCredential();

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
    return data['mode'] == RememberedUnlock.biometric.name &&
        data['store'] != noneStoreValue;
  }

  /// The protected store holding the current record's credential, if any.
  Future<FlutterSecureStorage?> _protectedStoreInUse() async {
    if (!await hasProtectedBiometricRecord()) return null;
    final raw = await storage.read(key: recordKey);
    final data = jsonDecode(raw!) as Map<String, dynamic>;
    return data['store'] == protectedStoreValue
        ? protectedStorage
        : legacyProtectedStorage;
  }

  Future<String?> read(RememberedUnlock mode, {String? pin}) async {
    if (!await canRememberFor(mode)) return null;
    final raw = await storage.read(key: recordKey);
    if (raw == null) return null;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    if (data['mode'] != mode.name &&
        !(mode == RememberedUnlock.pin && data['pinFallback'] == true)) {
      return null;
    }
    if (mode == RememberedUnlock.biometric) {
      if (!supportsBiometricProtection) return null;
      // A `none` record deliberately holds no reusable credential.
      if (data['store'] == noneStoreValue) return null;
      // A record without `store` predates the device-auth namespace and must
      // keep reading from the legacy strong-biometric namespace.
      final target = data['store'] == protectedStoreValue
          ? protectedStorage
          : legacyProtectedStorage;
      return tracker.run(() => target.read(key: recordKey));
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
      return await CryptoCompute.decrypt(
        SecretBox(
          base64Decode(data['ciphertext'] as String),
          nonce: base64Decode(data['nonce'] as String),
          mac: Mac(base64Decode(data['mac'] as String)),
        ),
        await key.extractBytes(),
        'tokn.remembered.pin.v2',
      );
    } finally {
      key.destroy();
    }
  }

  Future<void> write(
    String password,
    RememberedUnlock mode, {
    bool pinFallback = false,
  }) async {
    if (!await canRememberFor(mode)) {
      // Keep only the password-wrapped vault key on phones without a lock.
      // Do not initialize the authentication-bound store, even for deletion.
      await storage.delete(key: recordKey);
      await storage.delete(key: legacyKey);
      return;
    }
    final previousStore = await _protectedStoreInUse();
    final data = <String, dynamic>{'mode': mode.name};
    if (mode == RememberedUnlock.biometric && pinFallback) {
      data['pinFallback'] = true;
      data['password'] = password;
    }
    if (mode == RememberedUnlock.biometric) {
      final canProtect =
          supportsBiometricProtection && await canUseProtectedCredential();
      if (canProtect) {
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
        data['store'] = protectedStoreValue;
      } else {
        // The OS screen-lock gate still authenticates the user; the vault
        // password is requested afterwards because no credential is stored.
        data['store'] = noneStoreValue;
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
    // Only after the new record is verified may the previous protected entry be
    // discarded. Stores that were never used are left uninitialized: opening
    // one makes the plugin generate a Keystore key.
    if (previousStore != null &&
        !(identical(previousStore, protectedStorage) &&
            data['store'] == protectedStoreValue)) {
      try {
        await tracker.run(() => previousStore.delete(key: recordKey));
      } catch (_) {
        // A stale entry that cannot be cleaned up is harmless.
      }
    }
  }
}
