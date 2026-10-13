import 'package:auth_app/data/services/security_service.dart';
import 'package:auth_app/data/services/app_pin_service.dart';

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

  Future<SecuritySettings> loadSettings() async {
    final appLockEnabled = await _service.isAppLockEnabled();
    final passwordEnabled = await _service.hasVaultPassword(
      metadataOnly: appLockEnabled,
    );
    return SecuritySettings(
      vaultPasswordEnabled: passwordEnabled,
      biometricUnlockEnabled: await _service.isBiometricUnlockEnabled(),
      appPinEnabled: await _service.hasAppPin(),
      appLockEnabled: appLockEnabled,
      screenPrivacyEnabled: await _service.isScreenPrivacyEnabled(),
      hideCodes: await _service.areCodesHidden(),
      showNextCode: await _service.isNextCodeShown(),
      copyWhenHiddenEnabled: await _service.isCopyWhenHiddenEnabled(),
      tapToCopyEnabled: await _service.isTapToCopyEnabled(),
      onlineIconsEnabled: await _service.areOnlineIconsEnabled(),
      showAccountName: await _service.isAccountNameShown(),
      accountSort: await _service.accountSort(),
      gridViewEnabled: await _service.isGridViewEnabled(),
      themeMode: await _service.themeMode(),
      accentColor: await _service.accentColor(),
      deviceAccent: await _service.deviceAccent(),
      onboardingComplete:
          await _service.isOnboardingComplete() && passwordEnabled,
      localeCode: await _service.localeCode(),
    );
  }

  Future<bool> canAuthenticate() => _service.canAuthenticate();
  Future<bool> hasBiometrics() => _service.hasBiometrics();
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
