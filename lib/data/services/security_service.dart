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

class SecuritySettingsSnapshot {
  const SecuritySettingsSnapshot({
    required this.appLockEnabled,
    required this.vaultPasswordEnabled,
    required this.biometricUnlockEnabled,
    required this.appPinEnabled,
    required this.screenPrivacyEnabled,
    required this.hideCodes,
    required this.showNextCode,
    required this.copyWhenHiddenEnabled,
    required this.tapToCopyEnabled,
    required this.onlineIconsEnabled,
    required this.showAccountName,
    required this.accountSort,
    required this.gridViewEnabled,
    required this.themeMode,
    required this.accentColor,
    required this.deviceAccent,
    required this.onboardingComplete,
    required this.localeCode,
    this.vaultOrphaned = false,
  });

  final bool appLockEnabled;
  final bool vaultPasswordEnabled;
  final bool biometricUnlockEnabled;
  final bool appPinEnabled;
  final bool screenPrivacyEnabled;
  final bool hideCodes;
  final bool showNextCode;
  final bool copyWhenHiddenEnabled;
  final bool tapToCopyEnabled;
  final bool onlineIconsEnabled;
  final bool showAccountName;
  final String accountSort;
  final bool gridViewEnabled;
  final String themeMode;
  final String accentColor;
  final int? deviceAccent;
  final bool onboardingComplete;
  final String localeCode;
  final bool vaultOrphaned;
}

/// Non-critical preferences loaded after the first usable frame.
///
/// [hideCodes] and [showAccountName] are privacy-critical and already part of
/// [SecuritySettingsSnapshot]; they are kept here for callers that read the
/// deferred group as a whole.
class SecurityDeferredSettings {
  const SecurityDeferredSettings({
    required this.hideCodes,
    required this.showNextCode,
    required this.copyWhenHiddenEnabled,
    required this.tapToCopyEnabled,
    required this.onlineIconsEnabled,
    required this.showAccountName,
    required this.accountSort,
    required this.gridViewEnabled,
  });

  final bool hideCodes;
  final bool showNextCode;
  final bool copyWhenHiddenEnabled;
  final bool tapToCopyEnabled;
  final bool onlineIconsEnabled;
  final bool showAccountName;
  final String accountSort;
  final bool gridViewEnabled;
}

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
  Future<bool> Function()? _passwordConfirmation;
  void Function()? _vaultUnlockStarted;

  void setVaultUnlockStarted(void Function()? callback) =>
      _vaultUnlockStarted = callback;

  void setPinAuthentication(Future<bool> Function()? callback) =>
      _pinAuthentication = callback;

  /// Registers the interaction that confirms the vault password when a
  /// sensitive action needs authentication and no app PIN or screen lock is
  /// available. Return true only after the password was verified.
  void setPasswordConfirmation(Future<bool> Function()? callback) =>
      _passwordConfirmation = callback;

  Future<bool> hasAppPin() => _appPin.isConfigured();

  /// Loads only the settings needed to decide the lock state, paint the first
  /// usable frame and keep codes/account names private. Non-critical
  /// preferences are loaded separately.
  ///
  /// The first `FlutterSecureStorage` call initializes EncryptedSharedPreferences
  /// and the Keystore, so batching the reads avoids extra round trips.
  Future<SecuritySettingsSnapshot> loadCriticalSettings() async {
    const keys = <String>[
      _appLockKey,
      _biometricKey,
      AppPinService.storageKey,
      SecureAccountStore.sqlRootStorageKey,
      SecureAccountStore.passwordProtectionKey,
      _screenPrivacyKey,
      _themeModeKey,
      _accentColorKey,
      _onboardingCompleteKey,
      _localeKey,
      _hideCodesKey,
      _showAccountNameKey,
    ];
    final accentFuture = _deviceAccentForStartup();
    final orphanedFuture = _isOrphanedVault();
    final values = await _readKeys(keys);
    final deviceAccent = await accentFuture;
    final vaultOrphaned = await orphanedFuture;

    final appLockEnabled = values[_appLockKey] == 'true';
    final appPinEnabled = values[AppPinService.storageKey] != null;
    final biometricUnlockEnabled =
        appLockEnabled && (!appPinEnabled || values[_biometricKey] == 'true');

    final root = values[SecureAccountStore.sqlRootStorageKey];
    final bool vaultPasswordEnabled;
    if (appLockEnabled) {
      // Never inspect the vault before the app-access challenge. Without the
      // marker, only installations that finished onboarding are assumed to
      // have a vault password; first-time onboarding stays locked and avoids
      // a phantom vault on a background trip.
      final marker = values[SecureAccountStore.passwordProtectionKey];
      vaultPasswordEnabled = marker == null
          ? values[_onboardingCompleteKey] == 'true'
          : marker == 'true';
    } else if (root != null) {
      vaultPasswordEnabled =
          _accountStore?.passwordProtectedFromRoot(root) ?? false;
    } else {
      vaultPasswordEnabled = await _accountStore?.requiresPassword() ?? false;
    }

    final screenPrivacy = values[_screenPrivacyKey];
    return SecuritySettingsSnapshot(
      appLockEnabled: appLockEnabled,
      vaultPasswordEnabled: vaultPasswordEnabled,
      biometricUnlockEnabled: biometricUnlockEnabled,
      appPinEnabled: appPinEnabled,
      screenPrivacyEnabled: supportsScreenPrivacy
          ? screenPrivacy == null || screenPrivacy == 'true'
          : false,
      // Privacy-critical: the first frame must never show a code or an account
      // name that the stored preference hides.
      hideCodes: values[_hideCodesKey] == 'true',
      showAccountName: values[_showAccountNameKey] != 'false',
      // Filled in by [loadDeferredSettings] after the first frame.
      showNextCode: false,
      copyWhenHiddenEnabled: false,
      tapToCopyEnabled: false,
      onlineIconsEnabled: false,
      accountSort: 'oldest',
      gridViewEnabled: false,
      themeMode: values[_themeModeKey] ?? 'system',
      accentColor: values[_accentColorKey] ?? 'emerald',
      deviceAccent: deviceAccent,
      onboardingComplete:
          values[_onboardingCompleteKey] == 'true' && vaultPasswordEnabled,
      localeCode: values[_localeKey] ?? 'system',
      vaultOrphaned: vaultOrphaned,
    );
  }

  Future<bool> _isOrphanedVault() async {
    try {
      return await _accountStore?.isOrphaned() ?? false;
    } catch (_) {
      // Existence checks must never block a normal launch.
      return false;
    }
  }

  /// Clears the leftover security settings of a vault whose encrypted database
  /// no longer exists, so onboarding can run again.
  ///
  /// Theme, accent and locale preferences are deliberately kept.
  Future<void> resetOrphanedVault() async {
    final store = _accountStore;
    if (store == null) {
      throw StateError('Account storage is unavailable.');
    }
    await store.discardOrphanedVault();
    await _storage.delete(key: _appLockKey);
    await _storage.delete(key: _biometricKey);
    await _storage.delete(key: _onboardingCompleteKey);
    await _appPin.remove();
    await _remembered.reset();
    clearVaultKey();
  }

  /// Loads preferences that do not affect lock state or first paint.
  Future<SecurityDeferredSettings> loadDeferredSettings() async {
    try {
      // Users who unlock with biometrics and never type the PIN would
      // otherwise keep a plaintext record forever.
      await _appPin.migratePlaintext();
    } catch (_) {
      // Non-critical: a plaintext record stays valid until the next
      // verification.
    }
    const keys = <String>[
      _hideCodesKey,
      _showNextCodeKey,
      _copyWhenHiddenKey,
      _tapToCopyKey,
      _onlineIconsKey,
      _showAccountNameKey,
      _accountSortKey,
      _gridViewKey,
    ];
    final values = await _readKeys(keys);
    return SecurityDeferredSettings(
      hideCodes: values[_hideCodesKey] == 'true',
      showNextCode: values[_showNextCodeKey] == 'true',
      copyWhenHiddenEnabled: values[_copyWhenHiddenKey] == 'true',
      tapToCopyEnabled: values[_tapToCopyKey] == 'true',
      onlineIconsEnabled: values[_onlineIconsKey] == 'true',
      showAccountName: values[_showAccountNameKey] != 'false',
      accountSort: values[_accountSortKey] ?? 'oldest',
      gridViewEnabled: values[_gridViewKey] == 'true',
    );
  }

  Future<Map<String, String?>> _readKeys(List<String> keys) async {
    final values = <String, String?>{};
    await Future.wait(
      keys.map((key) async {
        values[key] = await _storage.read(key: key);
      }),
    );
    return values;
  }

  static const _transactionalKeys = <String>[
    AppPinService.storageKey,
    _biometricKey,
    _appLockKey,
    RememberedVaultPassword.recordKey,
    RememberedVaultPassword.legacyKey,
  ];

  /// Runs an app-lock change atomically across ordinary secure storage.
  ///
  /// The protected convenience-credential store cannot be snapshotted, but it
  /// always holds the same vault password, so restoring the ordinary record is
  /// enough to point it back at the previous store after a failure.
  Future<T> _settingsTransaction<T>(Future<T> Function() body) async {
    final snapshot = await _readKeys(_transactionalKeys);
    final verifiedPin = _verifiedPin;
    final databaseCredentialRemembered = _databaseCredentialRemembered;
    try {
      return await body();
    } catch (_) {
      for (final key in _transactionalKeys) {
        final value = snapshot[key];
        if (value == null) {
          await _storage.delete(key: key);
        } else {
          await _storage.write(key: key, value: value);
        }
      }
      _verifiedPin = verifiedPin;
      _databaseCredentialRemembered = databaseCredentialRemembered;
      rethrow;
    }
  }

  Future<int?> _deviceAccentForStartup() async {
    try {
      return await deviceAccent().timeout(const Duration(milliseconds: 150));
    } catch (_) {
      return null;
    }
  }

  Future<PinVerification> verifyAppPin(String pin) async {
    final epoch = _credentialEpoch;
    final result = await _appPin.verify(pin);
    if (epoch != _credentialEpoch) {
      return const PinVerification(false, interrupted: true);
    }
    _verifiedPin = result.verified ? pin : null;
    return result;
  }

  Future<Duration> lockRemaining() => _appPin.lockRemaining();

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

  Future<void> setAppPin(String pin) => _settingsTransaction(() async {
    final password = await _passwordForChange();
    final biometrics = await isBiometricUnlockEnabled();
    // The protected write is the step that can prompt or fail, so it runs
    // before the PIN and flags are touched.
    if (password != null) {
      await _remembered.write(
        password,
        biometrics ? RememberedUnlock.biometric : RememberedUnlock.pin,
        pinFallback: biometrics,
      );
    }
    await _appPin.setPin(pin);
    await _storage.write(key: _biometricKey, value: biometrics.toString());
    _verifiedPin = pin;
    await _storage.write(key: _appLockKey, value: 'true');
  });

  Future<void> removeAppPin() => _settingsTransaction(() async {
    final biometrics = await isBiometricUnlockEnabled();
    final password = await _passwordForChange();
    if (!biometrics) {
      if (await hasDeviceLock()) {
        // Keep app lock on by switching to the phone's screen lock. This is
        // the same operation as switchToBiometrics; the caller already
        // authenticated, and the protected write authenticates when possible.
        if (!await _writeScreenLockUnlock(
          password,
          keepPinFallback: false,
        )) {
          throw StateError('Could not switch app lock to the screen lock.');
        }
      } else {
        // No device lock remains: turn app lock off (the UI confirms first).
        await setAppLockEnabled(false);
      }
    } else if (password != null) {
      await _remembered.write(password, RememberedUnlock.biometric);
    }
    await _appPin.remove();
    _verifiedPin = null;
  });

  /// Writes the convenience credential and flags that make the phone's screen
  /// lock (or biometrics) the app-lock method. Must run inside a transaction.
  Future<bool> _writeScreenLockUnlock(
    String? password, {
    bool keepPinFallback = true,
  }) async {
    if ((!RememberedVaultPassword.supportsBiometricProtection ||
            password == null) &&
        !await authenticateBiometrics()) {
      return false;
    }
    if (password != null) {
      await _remembered.write(
        password,
        RememberedUnlock.biometric,
        // The PIN fallback keeps a software copy of the credential, so it is
        // only written while a PIN will still exist afterwards.
        pinFallback: keepPinFallback && await hasAppPin(),
      );
    }
    await _storage.write(key: _biometricKey, value: 'true');
    await _storage.write(key: _appLockKey, value: 'true');
    return true;
  }

  Future<bool> switchToBiometrics() => _settingsTransaction(() async {
    if (!await hasDeviceLock()) return false;
    final password = await _passwordForChange();
    // On Android the protected write itself authenticates; with no app PIN
    // and a credential to protect, a separate OS prompt would only ask twice.
    final writeAuthenticates =
        !await hasAppPin() &&
        password != null &&
        await _remembered.writeAuthenticates();
    if (!writeAuthenticates && !await authenticate()) return false;
    return _writeScreenLockUnlock(password);
  });

  Future<bool> hasBiometrics() async {
    try {
      return (await _localAuthentication.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hasDeviceLock() async {
    try {
      return await _localAuthentication.isDeviceSupported();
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

  /// Whether the current session can read and write the vault right now.
  Future<bool> isVaultReady() async =>
      await _accountStore?.isVaultReady() ?? false;

  Future<bool> isBiometricUnlockEnabled() async {
    if (!await isAppLockEnabled()) return false;
    final value = await _storage.read(key: _biometricKey);
    return !await hasAppPin() || value == 'true';
  }

  Future<bool> disableBiometrics() => _settingsTransaction(() async {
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
  });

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
    final store = _accountStore;
    if (store == null) {
      throw StateError('Account storage is unavailable.');
    }
    final epoch = store.accessEpoch;
    if (await hasVaultPassword()) {
      // A retry after a failed final step must reopen the vault instead of
      // returning true while it is still locked.
      if (await store.isVaultReady()) return true;
      final password = await requestPassword();
      if (password == null) return false;
      if (epoch != store.accessEpoch) {
        throw StateError('Account key access expired.');
      }
      _vaultUnlockStarted?.call();
      await store.prepareUnlock(password: password);
      if (epoch != store.accessEpoch) {
        clearVaultKey();
        throw StateError('Account key access expired.');
      }
      try {
        await _rememberPassword(password);
      } catch (_) {
        // The password is already verified; a cancelled convenience write
        // must not fail setup or close the vault again.
        if (epoch != store.accessEpoch) {
          clearVaultKey();
          throw StateError('Account key access expired.');
        }
      }
      if (epoch != store.accessEpoch) {
        clearVaultKey();
        throw StateError('Account key access expired.');
      }
      _sessionPassword = password;
      return store.isVaultReady();
    }
    final password = await requestPassword();
    if (password == null) return false;
    if (epoch != store.accessEpoch) {
      throw StateError('Account key access expired.');
    }
    await store.setVaultPassword(password);
    try {
      await _rememberPassword(password);
    } catch (_) {
      // The password is already set. A convenience credential failure (for
      // example a cancelled protected write) must not fail onboarding or
      // leave the vault half-open.
      if (epoch != store.accessEpoch) {
        clearVaultKey();
        throw StateError('Account key access expired.');
      }
    }
    if (epoch != store.accessEpoch) {
      clearVaultKey();
      throw StateError('Account key access expired.');
    }
    _sessionPassword = password;
    return store.isVaultReady();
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
      try {
        await _rememberPassword(password);
      } catch (_) {
        // The password is already verified. A convenience credential failure
        // (for example a cancelled biometric prompt) must not lock the user
        // out again; a background lock still invalidates the unlock.
        if (epoch != store.accessEpoch) return false;
      }
      if (epoch != store.accessEpoch) return false;
      _sessionPassword = password;
      return true;
    } catch (_) {
      clearVaultKey();
      return false;
    }
  }

  /// Recovers vault access with the vault password alone, bypassing the app
  /// access challenge (which may be unrecoverably broken when the OS
  /// invalidated the protected biometric credential).
  ///
  /// A verified password also repairs the saved convenience credential so the
  /// next unlock can use biometrics again.
  Future<bool> recoverWithPassword(
    Future<String?> Function() requestPassword,
  ) async {
    try {
      clearVaultKey();
      final store = _accountStore;
      if (store == null) return false;
      final epoch = store.accessEpoch;
      if (!await hasVaultPassword()) return false;
      if (epoch != store.accessEpoch) return false;
      final password = await requestPassword();
      if (password == null || epoch != store.accessEpoch) {
        clearVaultKey();
        return false;
      }
      _vaultUnlockStarted?.call();
      // A wrong password makes prepareUnlock throw; nothing is reset then.
      await store.prepareUnlock(password: password);
      if (epoch != store.accessEpoch) {
        clearVaultKey();
        return false;
      }
      // Only after the password is verified may the stale record be reset.
      await _remembered.reset();
      // _rememberPassword caches the SQLCipher credential, so force a real
      // re-save after the reset.
      _databaseCredentialRemembered = false;
      try {
        await _rememberPassword(password);
      } catch (_) {
        // The verified password still unlocks even when the convenience
        // credential cannot be re-saved or the prompt was cancelled.
        if (epoch != store.accessEpoch) {
          clearVaultKey();
          return false;
        }
      }
      if (epoch != store.accessEpoch) {
        clearVaultKey();
        return false;
      }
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
        try {
          await _rememberPassword(_sessionPassword!);
        } catch (_) {
          // The vault is already unlocked; a convenience credential failure
          // must never undo a successful password unlock.
        }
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
    if (await canProtectApp()) return true;
    try {
      return await hasVaultPassword();
    } catch (_) {
      return false;
    }
  }

  /// Whether the app can be protected by a method that does not depend on the
  /// vault password: an app PIN or the phone's screen lock.
  Future<bool> canProtectApp() async =>
      await hasAppPin() || await hasDeviceLock();

  Future<void> verifyVaultPassword(String password) async {
    final store = _accountStore;
    if (store == null) {
      throw StateError('Your vault password is unavailable.');
    }
    await store.verifyVaultPassword(password);
  }

  Future<bool> _authenticatePin() async {
    try {
      return await _pinAuthentication?.call() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _authenticatePassword() async {
    try {
      return await _passwordConfirmation?.call() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    if (await hasAppPin()) return _authenticatePin();
    if (await hasDeviceLock()) {
      // A failed or cancelled OS prompt must never fall through to the vault
      // password: the user chose to authenticate with the screen lock.
      return authenticateBiometrics();
    }
    try {
      if (await hasVaultPassword()) return await _authenticatePassword();
    } catch (_) {
      // Fall through to refusal.
    }
    return false;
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
          // Device credentials (PIN, pattern, password) are accepted, so a
          // screen-lock-only phone can authenticate. The protected credential
          // store decides separately whether it can hold a reusable key.
          // ignore: avoid_redundant_argument_values
          biometricOnly: false,
        ),
      );
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticateAppLockChange(bool enabled) async {
    if (!await canProtectApp()) return false;
    if (enabled && !await hasAppPin()) {
      // Enabling app lock on Android with no PIN writes the protected
      // credential, which already authenticates the user.
      final password = await _passwordForChange();
      if (password != null && await _remembered.writeAuthenticates()) {
        return true;
      }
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

  Future<void> setAppLockEnabled(bool enabled) => _settingsTransaction(
    () async {
      final password = await _passwordForChange();
      if (password != null) {
        final pin = await hasAppPin();
        final biometricPreference = await _storage.read(key: _biometricKey);
        final biometric = enabled && (biometricPreference == 'true' || !pin);
        // The protected write runs before the flag so a cancelled prompt leaves
        // the previous lock state intact.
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
    },
  );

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
