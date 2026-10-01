import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/services/secure_account_store.dart';

class SecurityService {
  static bool get supportsScreenPrivacy =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static String get screenPrivacyDescription => !supportsScreenPrivacy
      ? 'Screen privacy is unavailable on this platform'
      : defaultTargetPlatform == TargetPlatform.iOS
      ? 'Hide Tokn in the app switcher'
      : 'Hide previews and block screenshots and recordings';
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
           ),
       _localAuthentication = localAuthentication ?? LocalAuthentication(),
       _nativeInteractionTracker =
           nativeInteractionTracker ?? NativeInteractionTracker();

  static const _appLockKey = 'authly.app_lock.enabled';
  static const _screenPrivacyKey = 'authly.screen_privacy.enabled';
  static const _hideCodesKey = 'authly.hide_codes.enabled';
  static const _showNextCodeKey = 'authly.show_next_code.enabled';
  static const _themeModeKey = 'authly.theme_mode';
  static const _accentColorKey = 'authly.accent_color';
  static const _onboardingCompleteKey = 'authly.onboarding.complete';
  static const _securityChannel = MethodChannel('authly/security');
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuthentication;
  final NativeInteractionTracker _nativeInteractionTracker;
  final SecureAccountStore? _accountStore;

  Future<bool> isAppLockEnabled() async =>
      await _storage.read(key: _appLockKey) == 'true' ||
      await _accountStore?.requiresAuthentication() == true;

  Future<bool> unlockAccounts() async {
    try {
      _accountStore?.clearVaultKey();
      if (await _accountStore?.requiresAuthentication() == true) {
        await _accountStore!.prepareUnlock();
        return true;
      }
      return await authenticate();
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

  Future<String> themeMode() async =>
      await _storage.read(key: _themeModeKey) ?? 'system';

  Future<String> accentColor() async =>
      await _storage.read(key: _accentColorKey) ?? 'emerald';

  Future<int?> deviceAccent() async {
    try {
      return await _securityChannel.invokeMethod<int>('getDeviceAccent');
    } on MissingPluginException {
      return null;
    }
  }

  Future<bool> isOnboardingComplete() async =>
      await _storage.read(key: _onboardingCompleteKey) == 'true';

  Future<bool> canAuthenticate() async =>
      supportsScreenPrivacy && await _localAuthentication.isDeviceSupported();

  Future<bool> authenticate() async {
    try {
      return await _nativeInteractionTracker.run(
        () => _localAuthentication.authenticate(
          localizedReason: 'Unlock Tokn to view your verification codes',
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

  Future<void> setThemeMode(String mode) =>
      _storage.write(key: _themeModeKey, value: mode);

  Future<void> setAccentColor(String color) =>
      _storage.write(key: _accentColorKey, value: color);

  Future<void> setOnboardingComplete() =>
      _storage.write(key: _onboardingCompleteKey, value: 'true');
}
