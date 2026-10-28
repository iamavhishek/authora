// ignore_for_file: curly_braces_in_flow_control_structures

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/app_pin_service.dart';
import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/l10n/app_localizations_ne.dart';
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
    RememberedVaultPassword? rememberedPassword,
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
           nativeInteractionTracker ?? NativeInteractionTracker() {
    _remembered =
        rememberedPassword ??
        RememberedVaultPassword(
          _storage,
          _nativeInteractionTracker,
          localAuthentication: _localAuthentication,
        );
    _accountStore?.addLockListener(_clearSession);
  }

  static const _biometricKey = 'tokn.biometric.enabled';
  static const _appLockKey = 'authly.app_lock.enabled';
  late final RememberedVaultPassword _remembered;
  String? _sessionPassword;
  bool _databaseCredentialRemembered = false;
  String? _verifiedPin;
  int _credentialEpoch = 0;
  static const _onlineIconsKey = 'tokn.online_icons.enabled';
  static const _screenPrivacyKey = 'authly.screen_privacy.enabled';
  static const _copyWhenHiddenKey = 'authly.copy_when_hidden.enabled';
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
  Future<PinVerification> verifyAppPin(String pin) async {
    final epoch = _credentialEpoch;
    final result = await _appPin.verify(pin);
    if (epoch != _credentialEpoch) return const PinVerification(false);
    _verifiedPin = result.verified ? pin : null;
    return result;
  }

  Future<RememberedUnlock> _unlockMode() async => !await isAppLockEnabled()
      ? RememberedUnlock.device
      : await hasAppPin()
      ? RememberedUnlock.pin
      : RememberedUnlock.biometric;

  Future<String?> _passwordForChange() async {
    final databaseKey = await _accountStore?.databaseUnlockCredential();
    if (databaseKey != null) return databaseKey;
    if (_sessionPassword != null) return _sessionPassword;
    final saved = await _remembered.read(
      await _unlockMode(),
      pin: _verifiedPin,
    );
    if (saved != null || await _remembered.hasRecord()) return saved;
    return _storage.read(key: RememberedVaultPassword.legacyKey);
  }

  Future<void> setAppPin(String pin) async {
    final password = await _passwordForChange();
    final biometrics = await isBiometricUnlockEnabled();
    await _appPin.setPin(pin);
    await _storage.write(key: _biometricKey, value: biometrics.toString());
    if (password != null) {
      await _remembered.write(
        password,
        biometrics ? RememberedUnlock.biometric : RememberedUnlock.pin,
        pinFallback: biometrics,
      );
    }
    _verifiedPin = pin;
    await _storage.write(key: _appLockKey, value: 'true');
  }

  Future<void> removeAppPin() async {
    final biometrics = await isBiometricUnlockEnabled();
    final password = await _passwordForChange();
    if (!biometrics) await setAppLockEnabled(false);
    if (biometrics && password != null) {
      await _remembered.write(password, RememberedUnlock.biometric);
    }
    await _appPin.remove();
    _verifiedPin = null;
  }

  Future<bool> switchToBiometrics() async {
    if (!await hasBiometrics() || !await authenticate()) return false;
    final password = await _passwordForChange();
    if ((!RememberedVaultPassword.supportsBiometricProtection ||
            password == null) &&
        !await authenticateBiometrics()) {
      return false;
    }
    if (password != null) {
      await _remembered.write(
        password,
        RememberedUnlock.biometric,
        pinFallback: await hasAppPin(),
      );
    }
    await _storage.write(key: _biometricKey, value: 'true');
    await _storage.write(key: _appLockKey, value: 'true');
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

  Future<bool> isBiometricUnlockEnabled() async {
    if (!await isAppLockEnabled()) return false;
    final value = await _storage.read(key: _biometricKey);
    return !await hasAppPin() || value == 'true';
  }

  Future<bool> disableBiometrics() async {
    final pin = await hasAppPin();
    if (!await authenticate()) return false;
    final password = await _passwordForChange();
    if (password != null) {
      await _remembered.write(
        password,
        pin ? RememberedUnlock.pin : RememberedUnlock.device,
      );
    }
    await _storage.write(key: _biometricKey, value: 'false');
    if (!pin) await _storage.write(key: _appLockKey, value: 'false');
    return true;
  }

  Future<void> _rememberPassword(String password) async {
    // SQLCipher's raw database key is the convenience credential. The vault
    // password is retained only in memory for explicit-password operations.
    final databaseCredential = await _accountStore?.databaseUnlockCredential();
    if (databaseCredential != null && _databaseCredentialRemembered) return;
    final credential = databaseCredential ?? password;
    if (await isBiometricUnlockEnabled()) {
      await _remembered.write(
        credential,
        RememberedUnlock.biometric,
        pinFallback: await hasAppPin(),
      );
    } else {
      await _remembered.write(credential, await _unlockMode());
    }
    _databaseCredentialRemembered = databaseCredential != null;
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
    await _rememberPassword(password);
    if (epoch != _accountStore.accessEpoch) {
      clearVaultKey();
      throw StateError('Account key access expired.');
    }
    _sessionPassword = password;
    return true;
  }

  Future<({bool authenticated, String? password})> _authenticateForUnlock({
    bool usePin = false,
  }) async {
    if (!await isAppLockEnabled()) {
      return (authenticated: true, password: null);
    }
    if (usePin) {
      if (!await hasAppPin()) return (authenticated: false, password: null);
      return (authenticated: await _authenticatePin(), password: null);
    }
    if (await isBiometricUnlockEnabled() &&
        await _remembered.hasProtectedBiometricRecord()) {
      // The OS-protected read authenticates and releases the credential in
      // one operation. Never precede it with a separate local_auth prompt.
      final password = await _remembered.read(RememberedUnlock.biometric);
      return (authenticated: password != null, password: password);
    }
    // PIN, legacy migration, and platforms without protected storage still
    // use their normal app-access challenge.
    return (
      authenticated: await isBiometricUnlockEnabled()
          ? await authenticateBiometrics()
          : await _authenticatePin(),
      password: null,
    );
  }

  Future<bool> unlockWithPassword(
    Future<String?> Function() requestPassword, {
    bool usePin = false,
  }) async {
    try {
      clearVaultKey();
      final epoch = _accountStore?.accessEpoch;
      final access = await _authenticateForUnlock(usePin: usePin);
      if (!access.authenticated) return false;
      if (epoch != _accountStore?.accessEpoch) return false;
      if (!await hasVaultPassword()) return true;
      final store = _accountStore!;
      if (epoch != store.accessEpoch) return false;
      var rememberedUnlocked = false;
      try {
        rememberedUnlocked = await _unlockSavedPassword(
          store,
          epoch!,
          protectedPassword: access.password,
        );
      } catch (_) {
        // A stale convenience credential must not block password recovery.
        // The selected app-access challenge above has already succeeded.
        if (epoch != store.accessEpoch) return false;
      }
      if (rememberedUnlocked) {
        return true;
      }
      if (epoch != store.accessEpoch) return false;
      final password = await requestPassword();
      if (password == null || epoch != store.accessEpoch) {
        clearVaultKey();
        return false;
      }
      _vaultUnlockStarted?.call();
      await store.prepareUnlock(password: password);
      await _rememberPassword(password);
      if (epoch != store.accessEpoch) return false;
      _sessionPassword = password;
      return true;
    } catch (_) {
      clearVaultKey();
      return false;
    }
  }

  Future<bool> unlockAccounts({bool usePin = false}) async {
    try {
      clearVaultKey();
      final epoch = _accountStore?.accessEpoch;
      final access = await _authenticateForUnlock(usePin: usePin);
      if (!access.authenticated) return false;
      if (epoch != _accountStore?.accessEpoch) return false;
      if (!await hasVaultPassword()) return true;
      final store = _accountStore!;
      if (epoch != store.accessEpoch) return false;
      return await _unlockSavedPassword(
        store,
        epoch!,
        protectedPassword: access.password,
      );
    } catch (_) {
      clearVaultKey();
      return false;
    }
  }

  Future<bool> _unlockSavedPassword(
    SecureAccountStore store,
    int epoch, {
    String? protectedPassword,
  }) async {
    final mode = await _unlockMode();
    if (!await _remembered.canRememberFor(mode)) return false;

    final saved =
        protectedPassword ?? await _remembered.read(mode, pin: _verifiedPin);

    if (epoch != store.accessEpoch) return false;
    // Legacy records are accepted only for a one-time migration after the
    // selected app-access challenge. A v2 failure never falls back to v1.
    final password =
        saved ??
        (await _remembered.hasRecord()
            ? null
            : await _storage.read(key: RememberedVaultPassword.legacyKey) ??
                  await store.recoverLegacyPassword());
    if (password == null || epoch != store.accessEpoch) return false;
    _vaultUnlockStarted?.call();
    if (password.startsWith(SecureAccountStore.databaseCredentialPrefix)) {
      await store.prepareDatabaseUnlock(password);

      if (epoch != store.accessEpoch) return false;
      _sessionPassword = null;
      _databaseCredentialRemembered = true;
      return true;
    }
    await store.prepareUnlock(password: password);

    if (epoch != store.accessEpoch) return false;
    if (await store.usesSqlCipher() ||
        saved == null ||
        (mode == RememberedUnlock.pin &&
            await _remembered.needsPinMigration())) {
      await _rememberPassword(password);
    }
    if (epoch != store.accessEpoch) return false;
    _sessionPassword = password;
    return epoch == store.accessEpoch;
  }

  void _clearSession() {
    _credentialEpoch++;
    _sessionPassword = null;
    _databaseCredentialRemembered = false;
    _verifiedPin = null;
  }

  void clearVaultKey() {
    _clearSession();
    _accountStore?.clearVaultKey();
  }

  Future<void> finalizeAccountUnlock() async {
    final store = _accountStore;
    final epoch = store?.accessEpoch;
    if (store != null && await store.requiresPassword()) {
      await store.finishPasswordUnlock(epoch!);
      if (_sessionPassword != null && await store.usesSqlCipher()) {
        await _rememberPassword(_sessionPassword!);
      }
    }
  }

  Future<bool> isScreenPrivacyEnabled() async {
    if (!supportsScreenPrivacy) return false;
    final value = await _storage.read(key: _screenPrivacyKey);
    return value == null || value == 'true';
  }

  Future<bool> areOnlineIconsEnabled() async =>
      await _storage.read(key: _onlineIconsKey) == 'true';

  Future<void> setOnlineIconsEnabled(bool enabled) =>
      _storage.write(key: _onlineIconsKey, value: enabled.toString());

  Future<bool> isCopyWhenHiddenEnabled() async =>
      await _storage.read(key: _copyWhenHiddenKey) == 'true';

  Future<void> setCopyWhenHiddenEnabled(bool enabled) =>
      _storage.write(key: _copyWhenHiddenKey, value: enabled.toString());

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

  Future<bool> _authenticatePin() async {
    try {
      return await _pinAuthentication?.call() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    if (await hasAppPin()) return _authenticatePin();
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
    final password = await _passwordForChange();
    if (password != null) {
      final pin = await hasAppPin();
      final biometricPreference = await _storage.read(key: _biometricKey);
      final biometric = enabled && (biometricPreference == 'true' || !pin);
      await _remembered.write(
        password,
        !enabled
            ? RememberedUnlock.device
            : biometric
            ? RememberedUnlock.biometric
            : RememberedUnlock.pin,
        pinFallback: biometric && pin,
      );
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
