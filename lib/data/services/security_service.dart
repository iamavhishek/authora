import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class SecurityService {
  SecurityService({
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuthentication,
  }) : _storage = storage ?? const FlutterSecureStorage(),
       _localAuthentication = localAuthentication ?? LocalAuthentication();

  static const _appLockKey = 'authly.app_lock.enabled';
  static const _securityChannel = MethodChannel('authly/security');
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuthentication;

  Future<bool> isAppLockEnabled() async =>
      await _storage.read(key: _appLockKey) == 'true';

  Future<bool> canAuthenticate() => _localAuthentication.isDeviceSupported();

  Future<bool> authenticate() async {
    try {
      return await _localAuthentication.authenticate(
        localizedReason: 'Unlock Authly to view your verification codes',
        biometricOnly: false,
        persistAcrossBackgrounding: true,
        sensitiveTransaction: true,
      );
    } catch (_) {
      return false;
    }
  }

  Future<void> setAppLockEnabled(bool enabled) =>
      _storage.write(key: _appLockKey, value: enabled.toString());

  Future<void> enableScreenProtection() async {
    try {
      await _securityChannel.invokeMethod<void>('enableScreenProtection');
    } on MissingPluginException {
      // Some desktop targets do not expose native screenshot controls.
    }
  }
}
