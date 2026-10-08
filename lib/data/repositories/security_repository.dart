import 'package:auth_app/data/services/security_service.dart';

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
    this.localeCode = 'system',
    this.tapToCopyEnabled = false,
    this.showAccountName = true,
    this.accountSort = 'oldest',
    this.gridViewEnabled = false,
    this.launcherIconSyncEnabled = false,
  });
  final bool appLockEnabled;
  final bool screenPrivacyEnabled;
  final bool hideCodes;
  final bool showNextCode;
  final bool tapToCopyEnabled;
  final bool showAccountName;
  final String accountSort;
  final bool gridViewEnabled;
  final bool launcherIconSyncEnabled;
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
    await _service.restoreLauncherIcon();
    return SecuritySettings(
      appLockEnabled: await _service.isAppLockEnabled(),
      screenPrivacyEnabled: await _service.isScreenPrivacyEnabled(),
      hideCodes: await _service.areCodesHidden(),
      showNextCode: await _service.isNextCodeShown(),
      tapToCopyEnabled: await _service.isTapToCopyEnabled(),
      showAccountName: await _service.isAccountNameShown(),
      accountSort: await _service.accountSort(),
      gridViewEnabled: await _service.isGridViewEnabled(),
      launcherIconSyncEnabled: await _service.isLauncherIconSyncEnabled(),
      themeMode: await _service.themeMode(),
      accentColor: await _service.accentColor(),
      deviceAccent: await _service.deviceAccent(),
      onboardingComplete: await _service.isOnboardingComplete(),
      localeCode: await _service.localeCode(),
    );
  }

  Future<bool> canAuthenticate() => _service.canAuthenticate();
  Future<bool> authenticate() => _service.authenticate();
  Future<bool> authenticateAppLockChange(bool enabled) =>
      _service.authenticateAppLockChange(enabled);
  Future<bool> unlockAccounts() => _service.unlockAccounts();
  void clearVaultKey() => _service.clearVaultKey();
  Future<void> finalizeAccountUnlock() => _service.finalizeAccountUnlock();
  Future<void> copySensitiveCode(String code) =>
      _service.copySensitiveCode(code);
  Future<void> setAppLockEnabled(bool enabled) =>
      _service.setAppLockEnabled(enabled);
  Future<void> setScreenPrivacyEnabled(bool enabled) =>
      _service.setScreenPrivacyEnabled(enabled);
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
  Future<void> setLauncherIconSyncEnabled(bool enabled) =>
      _service.setLauncherIconSyncEnabled(enabled);
  Future<void> setLocaleCode(String code) => _service.setLocaleCode(code);
  Future<void> setOnboardingComplete() => _service.setOnboardingComplete();
}
