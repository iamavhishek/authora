import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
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

  static const _biometricUnlockKey = 'tokn.biometric_unlock.enabled';
  static const _appLockKey = 'authly.app_lock.enabled';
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

  Future<bool> isAppLockEnabled() async =>
      await _storage.read(key: _appLockKey) == 'true' ||
      await _accountStore?.requiresAuthentication() == true;

  Future<bool> hasVaultPassword() async =>
      await _accountStore?.requiresPassword() == true;

  Future<bool> isBiometricUnlockEnabled() async =>
      await isAppLockEnabled() &&
      await _storage.read(key: _biometricUnlockKey) == 'true';

  Future<void> setBiometricUnlock(bool enabled, {String? password}) async {
    final store = _accountStore;
    if (store == null || !await store.requiresAuthentication()) {
      throw StateError('Enable device authentication first.');
    }
    if (!supportsScreenPrivacy && !await authenticate()) {
      throw StateError('Authentication cancelled.');
    }
    await store.setBiometricUnlock(enabled, password: password);
    await _storage.write(key: _biometricUnlockKey, value: enabled.toString());
  }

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
    return true;
  }

  Future<bool> unlockWithPassword(
    Future<String?> Function() requestPassword,
  ) async {
    try {
      _accountStore?.clearVaultKey();
      if (!await hasVaultPassword()) return await unlockAccounts();
      if (await isBiometricUnlockEnabled() && await unlockAccounts()) {
        return true;
      }
      final store = _accountStore!;
      final epoch = store.accessEpoch;
      final password = await requestPassword();
      if (password == null || epoch != store.accessEpoch) return false;
      if (await store.requiresAuthentication() && !(supportsScreenPrivacy)) {
        if (!await authenticate()) return false;
      }
      await store.prepareUnlock(password: password);
      return true;
    } catch (_) {
      _accountStore?.clearVaultKey();
      return false;
    }
  }

  Future<bool> unlockAccounts() async {
    try {
      _accountStore?.clearVaultKey();
      if (await hasVaultPassword() && !await isBiometricUnlockEnabled()) {
        return false;
      }
      final protectedVault =
          await _accountStore?.requiresAuthentication() == true;
      final keyReadAuthenticates =
          !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS);
      if (protectedVault && keyReadAuthenticates) {
        // Mobile vault reads are OS-authenticated operations. Android uses
        // requireBiometricsPerOperation, and prepareUnlock clears cached keys.
        // A separate local_auth challenge would prompt a second time.
        if (await hasVaultPassword()) {
          await _accountStore!.prepareUnlock(biometric: true);
        } else {
          await _accountStore!.prepareUnlock();
        }
        return true;
      }
      if (!await authenticate()) return false;
      if (protectedVault) {
        if (await hasVaultPassword()) {
          await _accountStore!.prepareUnlock(biometric: true);
        } else {
          await _accountStore!.prepareUnlock();
        }
      }
      return true;
    } catch (_) {
      _accountStore?.clearVaultKey();
      return false;
    }
  }

  void clearVaultKey() => _accountStore?.clearVaultKey();

  Future<void> finalizeAccountUnlock() async {
    final store = _accountStore;
    if (store == null) return;
    final epoch = store.accessEpoch;
    if (!await store.requiresAuthentication() &&
        await _storage.read(key: _appLockKey) == 'true') {
      await store.migrateAfterAuthentication(epoch);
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

  /// Device authentication (biometrics / device PIN) is available on every
  /// desktop and mobile target; only screen privacy is limited to Android
  /// and iOS, so it must not gate this check.
  Future<bool> canAuthenticate() async {
    try {
      return await _localAuthentication.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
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
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateAppLockChange(bool enabled) async {
    // Android authenticates the protected key write; Apple authenticates its

    // verification read. Save the preference only after migration succeeds.
    if (enabled && supportsScreenPrivacy && _accountStore != null) {
      return true;
    }
    return authenticate();
  }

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
    if (_accountStore != null) {
      await _accountStore.setAuthenticationRequired(enabled);
    }
    if (!enabled) await _storage.delete(key: _biometricUnlockKey);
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
