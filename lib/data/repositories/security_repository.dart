import 'package:auth_app/data/services/security_service.dart';

class SecuritySettings {
  const SecuritySettings({
    required this.appLockEnabled,
    required this.screenPrivacyEnabled,
  });
  final bool appLockEnabled;
  final bool screenPrivacyEnabled;
}

class SecurityRepository {
  SecurityRepository(this._service);
  final SecurityService _service;

  Future<SecuritySettings> loadSettings() async => SecuritySettings(
    appLockEnabled: await _service.isAppLockEnabled(),
    screenPrivacyEnabled: await _service.isScreenPrivacyEnabled(),
  );
  Future<bool> canAuthenticate() => _service.canAuthenticate();
  Future<bool> authenticate() => _service.authenticate();
  Future<void> setAppLockEnabled(bool enabled) =>
      _service.setAppLockEnabled(enabled);
  Future<void> setScreenPrivacyEnabled(bool enabled) =>
      _service.setScreenPrivacyEnabled(enabled);
}
