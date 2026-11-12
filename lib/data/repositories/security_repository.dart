import 'package:authora/data/services/app_pin_service.dart';
import 'package:authora/data/services/security_service.dart';

class SecuritySettings {
  const SecuritySettings({
    required this.appLockEnabled,
    required this.screenPrivacyEnabled,
    required this.hideCodes,
    required this.showNextCode,
    required this.themeMode,
    required this.accentColor,
    required this.deviceAccent,
    required this.onboardingComplete,
    this.vaultPasswordEnabled = false,
    this.biometricUnlockEnabled = false,
    this.appPinEnabled = false,
    this.localeCode = 'system',
    this.tapToCopyEnabled = false,
    this.copyWhenHiddenEnabled = false,
    this.onlineIconsEnabled = false,
    this.showAccountName = true,
    this.accountSort = 'oldest',
    this.gridViewEnabled = false,
  });
  final bool appLockEnabled;
  final bool vaultPasswordEnabled;
  final bool biometricUnlockEnabled;
  final bool appPinEnabled;
  final bool screenPrivacyEnabled;
  final bool hideCodes;
  final bool showNextCode;
  final bool tapToCopyEnabled;
  final bool copyWhenHiddenEnabled;
  final bool onlineIconsEnabled;
  final bool showAccountName;
  final String accountSort;
  final bool gridViewEnabled;
  final String themeMode;
  final String accentColor;
  final int? deviceAccent;
  final bool onboardingComplete;
  final String localeCode;
}

class SecurityRepository {
  SecurityRepository(this._service);
  final SecurityService _service;
  Future<SecuritySettings>? _inFlight;

  /// Loads the critical settings once per cold start. Concurrent callers (the
  /// auth and security BLoCs both load at startup) share the same future.
  Future<SecuritySettings> loadSettings() {
    final inFlight = _inFlight;
    if (inFlight != null) return inFlight;
    late final Future<SecuritySettings> future;
    future = _service.loadCriticalSettings().then(_toSettings).whenComplete(() {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  Future<SecurityDeferredSettings> loadDeferredSettings() =>
      _service.loadDeferredSettings();

  SecuritySettings _toSettings(SecuritySettingsSnapshot snapshot) =>
      SecuritySettings(
        appLockEnabled: snapshot.appLockEnabled,
        vaultPasswordEnabled: snapshot.vaultPasswordEnabled,
        biometricUnlockEnabled: snapshot.biometricUnlockEnabled,
        appPinEnabled: snapshot.appPinEnabled,
        screenPrivacyEnabled: snapshot.screenPrivacyEnabled,
        hideCodes: snapshot.hideCodes,
        showNextCode: snapshot.showNextCode,
        copyWhenHiddenEnabled: snapshot.copyWhenHiddenEnabled,
        tapToCopyEnabled: snapshot.tapToCopyEnabled,
        onlineIconsEnabled: snapshot.onlineIconsEnabled,
        showAccountName: snapshot.showAccountName,
        accountSort: snapshot.accountSort,
        gridViewEnabled: snapshot.gridViewEnabled,
        themeMode: snapshot.themeMode,
        accentColor: snapshot.accentColor,
        deviceAccent: snapshot.deviceAccent,
        onboardingComplete: snapshot.onboardingComplete,
        localeCode: snapshot.localeCode,
      );

  Future<bool> canAuthenticate() => _service.canAuthenticate();
  Future<bool> hasBiometrics() => _service.hasBiometrics();
  Future<bool> hasDeviceLock() => _service.hasDeviceLock();
  Future<bool> hasAppPin() => _service.hasAppPin();
  Future<void> setAppPin(String pin) => _service.setAppPin(pin);
  Future<void> removeAppPin() => _service.removeAppPin();
  Future<bool> disableBiometrics() => _service.disableBiometrics();
  Future<bool> switchToBiometrics() => _service.switchToBiometrics();
  Future<PinVerification> verifyAppPin(String pin) =>
      _service.verifyAppPin(pin);
  void setPinAuthentication(Future<bool> Function()? callback) =>
      _service.setPinAuthentication(callback);
  Future<bool> authenticate() => _service.authenticate();
  Future<bool> authenticateAppLockChange(bool enabled) =>
      _service.authenticateAppLockChange(enabled);
  Future<bool> setupVaultPassword(Future<String?> Function() requestPassword) =>
      _service.setupVaultPassword(requestPassword);
  Future<bool> unlockWithPassword(
    Future<String?> Function() requestPassword, {
    bool usePin = false,
  }) => _service.unlockWithPassword(requestPassword, usePin: usePin);
  Future<bool> unlockAccounts({bool usePin = false}) => usePin
      ? _service.unlockAccounts(usePin: true)
      : _service.unlockAccounts();
  void setVaultUnlockStarted(void Function()? callback) =>
      _service.setVaultUnlockStarted(callback);
  void clearVaultKey() => _service.clearVaultKey();
  Future<void> finalizeAccountUnlock() => _service.finalizeAccountUnlock();
  Future<void> copySensitiveCode(String code) =>
      _service.copySensitiveCode(code);
  Future<void> setAppLockEnabled(bool enabled) =>
      _service.setAppLockEnabled(enabled);
  Future<void> setScreenPrivacyEnabled(bool enabled) =>
      _service.setScreenPrivacyEnabled(enabled);
  Future<void> setOnlineIconsEnabled(bool enabled) =>
      _service.setOnlineIconsEnabled(enabled);
  Future<void> setCopyWhenHiddenEnabled(bool enabled) =>
      _service.setCopyWhenHiddenEnabled(enabled);
  Future<void> setCodesHidden(bool hidden) => _service.setCodesHidden(hidden);
  Future<void> setNextCodeShown(bool shown) => _service.setNextCodeShown(shown);
  Future<void> setTapToCopyEnabled(bool enabled) =>
      _service.setTapToCopyEnabled(enabled);
  Future<void> setAccountNameShown(bool shown) =>
      _service.setAccountNameShown(shown);
  Future<void> setAccountSort(String sort) => _service.setAccountSort(sort);
  Future<void> setGridViewEnabled(bool enabled) =>
      _service.setGridViewEnabled(enabled);
  Future<void> setThemeMode(String mode) => _service.setThemeMode(mode);
  Future<void> setAccentColor(String color) => _service.setAccentColor(color);
  Future<void> setLocaleCode(String code) => _service.setLocaleCode(code);
  Future<void> setOnboardingComplete() => _service.setOnboardingComplete();
}
