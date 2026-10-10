import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/app_pin_service.dart';
import 'package:auth_app/l10n/app_localizations_en.dart';
import 'package:auth_app/l10n/app_localizations_ne.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class SecurityService {
  static bool get supportsScreenPrivacy =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  SecurityService({
    FlutterSecureStorage? storage,
    LocalAuthentication? localAuthentication,
    NativeInteractionTracker? nativeInteractionTracker,
    this._accountStore,
  }) : _storage =
           storage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(
               resetOnError: false,
               migrateWithBackup: true,
             ),
             // No App Groups are used, so skip the data-protection keychain
             // on macOS: it would require the Keychain Sharing entitlement
             // plus provisioning, and the app would then only launch on the
             // Mac that built it for free developer accounts.
             mOptions: MacOsOptions(usesDataProtectionKeychain: false),
           ),
       _localAuthentication = localAuthentication ?? LocalAuthentication(),
       _nativeInteractionTracker =
           nativeInteractionTracker ?? NativeInteractionTracker();

  static const _appLockKey = 'authly.app_lock.enabled';
  static const _vaultPasswordKey = 'tokn.vault_password.v1';
  static const _screenPrivacyKey = 'authly.screen_privacy.enabled';
  static const _hideCodesKey = 'authly.hide_codes.enabled';
  static const _showNextCodeKey = 'authly.show_next_code.enabled';
  static const _tapToCopyKey = 'authly.tap_to_copy.enabled';
  static const _showAccountNameKey = 'authly.show_account_name.enabled';
  static const _accountSortKey = 'authly.account_sort';
  static const _gridViewKey = 'authly.accounts.grid_view';
  static const _themeModeKey = 'authly.theme_mode';
  static const _accentColorKey = 'authly.accent_color';
  static const _localeKey = 'authly.locale';
  static const _onboardingCompleteKey = 'authly.onboarding.complete';
  static const _securityChannel = MethodChannel('authly/security');
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuthentication;
  final NativeInteractionTracker _nativeInteractionTracker;
  final SecureAccountStore? _accountStore;
  late final _appPin = AppPinService(_storage);
  Future<bool> Function()? _pinAuthentication;
  void Function()? _vaultUnlockStarted;

  void setVaultUnlockStarted(void Function()? callback) =>
      _vaultUnlockStarted = callback;

  void setPinAuthentication(Future<bool> Function()? callback) =>
      _pinAuthentication = callback;

  Future<bool> hasAppPin() => _appPin.isConfigured();
  Future<PinVerification> verifyAppPin(String pin) => _appPin.verify(pin);
  Future<void> setAppPin(String pin) async {
    await _appPin.setPin(pin);
    await setAppLockEnabled(true);
  }

  Future<void> removeAppPin() async {
    // Disable access gating before removing its only credential.
    await setAppLockEnabled(false);
    await _appPin.remove();
  }

  Future<bool> switchToBiometrics() async {
    if (!await hasBiometrics() || !await authenticate()) return false;
    if (!await authenticateBiometrics()) return false;
    await setAppLockEnabled(true);
    await _appPin.remove();
    return true;
  }

  Future<bool> hasBiometrics() async {
    try {
      return (await _localAuthentication.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isAppLockEnabled() async =>
      await _storage.read(key: _appLockKey) == 'true';

  Future<bool> hasVaultPassword({bool metadataOnly = false}) async {
    if (metadataOnly) {
      // Never inspect the vault before the app-access challenge. Older
      // installations without this marker are checked after authentication.
      return await _accountStore?.passwordProtectionStatus() ?? true;
    }
    return await _accountStore?.requiresPassword() == true;
  }

  Future<bool> isBiometricUnlockEnabled() async => await isAppLockEnabled();

  Future<bool> setupVaultPassword(
    Future<String?> Function() requestPassword,
  ) async {
    if (_accountStore == null) {
      throw StateError('Account storage is unavailable.');
    }
    if (await hasVaultPassword()) return true;
    final epoch = _accountStore.accessEpoch;
    final password = await requestPassword();
    if (password == null) return false;
    if (epoch != _accountStore.accessEpoch) {
      throw StateError('Account key access expired.');
    }
    await _accountStore.setVaultPassword(password);
    await _storage.write(key: _vaultPasswordKey, value: password);
    return true;
  }

  Future<bool> unlockWithPassword(
    Future<String?> Function() requestPassword,
  ) async {
    try {
      _accountStore?.clearVaultKey();
      final epoch = _accountStore?.accessEpoch;
      if (await isAppLockEnabled() && !await authenticate()) return false;
      if (epoch != _accountStore?.accessEpoch) return false;
      if (!await hasVaultPassword()) return true;
      final store = _accountStore!;
      if (epoch != store.accessEpoch) return false;
      if (await _unlockSavedPassword(store, epoch!)) return true;
      final password = await requestPassword();
      if (password == null || epoch != store.accessEpoch) return false;
      await store.prepareUnlock(password: password);
      await _storage.write(key: _vaultPasswordKey, value: password);
      return true;
    } catch (_) {
      _accountStore?.clearVaultKey();
      return false;
    }
  }

  Future<bool> unlockAccounts() async {
    try {
      _accountStore?.clearVaultKey();
      final epoch = _accountStore?.accessEpoch;
      if (await isAppLockEnabled() && !await authenticate()) return false;
      if (epoch != _accountStore?.accessEpoch) return false;
      if (!await hasVaultPassword()) return true;
      final store = _accountStore!;
      if (epoch != store.accessEpoch) return false;
      return await _unlockSavedPassword(store, epoch!);
    } catch (_) {
      _accountStore?.clearVaultKey();
      return false;
    }
  }

  Future<bool> _unlockSavedPassword(SecureAccountStore store, int epoch) async {
    _vaultUnlockStarted?.call();
    final saved = await _storage.read(key: _vaultPasswordKey);
    if (epoch != store.accessEpoch) return false;
    final password = saved ?? await store.recoverLegacyPassword();
    if (password == null || epoch != store.accessEpoch) return false;
    await store.prepareUnlock(password: password);
    if (epoch != store.accessEpoch) return false;
    if (saved == null) {
      await _storage.write(key: _vaultPasswordKey, value: password);
    }
    return epoch == store.accessEpoch;
  }

  void clearVaultKey() => _accountStore?.clearVaultKey();

  Future<void> finalizeAccountUnlock() async {
    final store = _accountStore;
    final epoch = store?.accessEpoch;
    if (store != null && await store.requiresPassword()) {
      await store.finishPasswordUnlock(epoch!);
    }
  }

  Future<bool> isScreenPrivacyEnabled() async {
    if (!supportsScreenPrivacy) return false;
    final value = await _storage.read(key: _screenPrivacyKey);
    return value == null || value == 'true';
  }

  Future<bool> areCodesHidden() async =>
      await _storage.read(key: _hideCodesKey) == 'true';

  Future<bool> isNextCodeShown() async =>
      await _storage.read(key: _showNextCodeKey) == 'true';

  Future<bool> isTapToCopyEnabled() async =>
      await _storage.read(key: _tapToCopyKey) == 'true';

  Future<bool> isAccountNameShown() async =>
      await _storage.read(key: _showAccountNameKey) != 'false';

  Future<String> accountSort() async =>
      await _storage.read(key: _accountSortKey) ?? 'oldest';

  Future<bool> isGridViewEnabled() async =>
      await _storage.read(key: _gridViewKey) == 'true';

  Future<String> themeMode() async =>
      await _storage.read(key: _themeModeKey) ?? 'system';

  Future<String> accentColor() async =>
      await _storage.read(key: _accentColorKey) ?? 'emerald';

  /// Stored app locale: 'system' (default), 'en', or 'ne'.
  Future<String> localeCode() async =>
      await _storage.read(key: _localeKey) ?? 'system';

  Future<int?> deviceAccent() async {
    try {
      return await _securityChannel.invokeMethod<int>('getDeviceAccent');
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> isOnboardingComplete() async =>
      await _storage.read(key: _onboardingCompleteKey) == 'true';

  Future<bool> canAuthenticate() async {
    return await hasAppPin() || await hasBiometrics();
  }

  Future<bool> authenticate() async {
    if (await hasAppPin()) {
      try {
        return await _pinAuthentication?.call() ?? false;
      } catch (_) {
        return false;
      }
    }
    return authenticateBiometrics();
  }

  Future<bool> authenticateBiometrics() async {
    final locale = await _storage.read(key: _localeKey);
    // Reason strings come from the generated localizations (never
    // hardcoded) so arb edits can't silently desync the device prompt.
    final reason = locale == 'ne'
        ? AppLocalizationsNe().unlockReason
        : AppLocalizationsEn().unlockReason;
    try {
      return await _nativeInteractionTracker.run(
        () => _localAuthentication.authenticate(
          localizedReason: reason,
          persistAcrossBackgrounding: true,
          biometricOnly: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateAppLockChange(bool enabled) => authenticate();

  Future<void> copySensitiveCode(String code) async {
    try {
      await _securityChannel.invokeMethod<void>(
        'copySensitiveCode',
        <String, String>{'code': code},
      );
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: code));
    }
  }

  Future<void> setAppLockEnabled(bool enabled) async {
    await _storage.write(key: _appLockKey, value: enabled.toString());
  }

  Future<void> setScreenPrivacyEnabled(bool enabled) async {
    await _storage.write(key: _screenPrivacyKey, value: enabled.toString());
    try {
      await _securityChannel.invokeMethod<void>(
        'setScreenPrivacy',
        <String, bool>{'enabled': enabled},
      );
    } on MissingPluginException {
      // Some desktop targets do not expose native screenshot controls.
    }
  }

  Future<void> setCodesHidden(bool hidden) =>
      _storage.write(key: _hideCodesKey, value: hidden.toString());

  Future<void> setNextCodeShown(bool shown) =>
      _storage.write(key: _showNextCodeKey, value: shown.toString());

  Future<void> setTapToCopyEnabled(bool enabled) =>
      _storage.write(key: _tapToCopyKey, value: enabled.toString());

  Future<void> setAccountNameShown(bool shown) =>
      _storage.write(key: _showAccountNameKey, value: shown.toString());

  Future<void> setAccountSort(String sort) =>
      _storage.write(key: _accountSortKey, value: sort);

  Future<void> setGridViewEnabled(bool enabled) =>
      _storage.write(key: _gridViewKey, value: enabled.toString());

  Future<void> setThemeMode(String mode) =>
      _storage.write(key: _themeModeKey, value: mode);

  Future<void> setAccentColor(String color) =>
      _storage.write(key: _accentColorKey, value: color);

  Future<void> setLocaleCode(String code) =>
      _storage.write(key: _localeKey, value: code);

  Future<void> setOnboardingComplete() async {
    if (_accountStore != null && !await hasVaultPassword()) {
      throw StateError('Set up your vault password first.');
    }
    await _storage.write(key: _onboardingCompleteKey, value: 'true');
  }
}
