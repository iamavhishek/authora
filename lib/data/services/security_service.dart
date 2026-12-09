import 'package:authora/core/security/native_interaction_tracker.dart';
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
    this.vaultMissing = false,
  });

  final bool appLockEnabled;
  final bool vaultPasswordEnabled;
  final bool biometricUnlockEnabled;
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
  final bool vaultMissing;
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
  static const _legacyAppPinKey = 'tokn.app_pin.v1';
  static const _securityChannel = MethodChannel('authly/security');
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuthentication;
  final NativeInteractionTracker _nativeInteractionTracker;
  final SecureAccountStore? _accountStore;
  Future<bool> Function()? _passwordConfirmation;
  Future<String?> Function()? _passwordRequester;
  void Function()? _vaultUnlockStarted;

  void setVaultUnlockStarted(void Function()? callback) =>
      _vaultUnlockStarted = callback;

  /// Registers the interaction that confirms the vault password when a
  /// sensitive action needs authentication and no screen lock is available.
  /// Return true only after the password was verified.
  void setPasswordConfirmation(Future<bool> Function()? callback) =>
      _passwordConfirmation = callback;

  /// Registers the interaction that asks for the vault password during an
  /// automatic unlock. Stored next to the other prompt callbacks so the Bloc
  /// layer does not have to own UI closures.
  void setPasswordRequester(Future<String?> Function()? callback) =>
      _passwordRequester = callback;

  bool get hasPasswordRequester => _passwordRequester != null;

  Future<String?> requestVaultPassword() async =>
      await _passwordRequester?.call();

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
    // The app PIN was removed. Existing installs that used it are migrated to
    // "app lock off": the vault password is required, and the user can enable
    // screen-lock/biometric app lock again from Settings.
    if (values[_legacyAppPinKey] != null) {
      await _storage.delete(key: _legacyAppPinKey);
      await _storage.write(key: _appLockKey, value: 'false');
      await _storage.write(key: _biometricKey, value: 'false');
      await _remembered.clear();
      values[_appLockKey] = 'false';
      values[_biometricKey] = 'false';
    }
    final deviceAccent = await accentFuture;
    final vaultMissing = await orphanedFuture;

    var appLockEnabled = values[_appLockKey] == 'true';
    // A phone that lost its screen lock cannot use app lock any more. Turn it
    // off instead of leaving a lock screen with no usable method.
    if (appLockEnabled && !await hasDeviceLock()) {
      await _storage.write(key: _appLockKey, value: 'false');
      await _storage.write(key: _biometricKey, value: 'false');
      await _remembered.clear();
      values[_appLockKey] = 'false';
      values[_biometricKey] = 'false';
      appLockEnabled = false;
    }
    final biometricUnlockEnabled =
        appLockEnabled && values[_biometricKey] == 'true';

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
      vaultMissing: vaultMissing,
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
    await _storage.delete(key: _legacyAppPinKey);
    await _remembered.reset();
    clearVaultKey();
  }

  /// Loads preferences that do not affect lock state or first paint.
  Future<SecurityDeferredSettings> loadDeferredSettings() async {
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

  Future<RememberedUnlock> _unlockMode() async => !await isAppLockEnabled()
      ? RememberedUnlock.device
      : RememberedUnlock.biometric;

  Future<String?> _passwordForChange() async {
    final databaseKey = await _accountStore?.databaseUnlockCredential();
    if (databaseKey != null) return databaseKey;
    if (_sessionPassword != null) return _sessionPassword;
    final saved = await _remembered.read(await _unlockMode());
    if (saved != null || await _remembered.hasRecord()) return saved;
    return _storage.read(key: RememberedVaultPassword.legacyKey);
  }

  /// Writes the convenience credential and flags that make the phone's screen
  /// lock (or biometrics) the app-lock method. Must run inside a transaction.
  Future<bool> _writeScreenLockUnlock(String? password) async {
    if ((!RememberedVaultPassword.supportsBiometricProtection ||
            password == null) &&
        !await authenticateBiometrics()) {
      return false;
    }
    if (password != null) {
      await _remembered.write(password, RememberedUnlock.biometric);
    }
    await _storage.write(key: _biometricKey, value: 'true');
    await _storage.write(key: _appLockKey, value: 'true');
    return true;
  }

  Future<bool> switchToBiometrics() => _settingsTransaction(() async {
    if (!await hasDeviceLock()) return false;
    final password = await _passwordForChange();
    // On Android the protected write itself authenticates; with a credential
    // to protect, a separate OS prompt would only ask twice.
    final writeAuthenticates =
        password != null && await _remembered.writeAuthenticates();
    if (!writeAuthenticates && !await authenticateAppLockChange(true)) {
      return false;
    }
    return _writeScreenLockUnlock(password);
  });

  Future<bool> hasBiometrics() async {
    try {
      return (await _localAuthentication.getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isBiometricUnlockEnabled() async {
    if (!await isAppLockEnabled()) return false;
    // A removed phone screen lock must disable biometric app lock.
    return hasDeviceLock();
  }

  Future<bool> disableBiometrics() => _settingsTransaction(() async {
    if (!await authenticateAppLockChange(false)) return false;
    await _remembered.clear();
    _databaseCredentialRemembered = false;
    await _storage.write(key: _biometricKey, value: 'false');
    await _storage.write(key: _appLockKey, value: 'false');
    return true;
  });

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

  Future<void> _rememberPassword(String password) async {
    // Without app lock there is no reusable credential: the vault password is
    // required on every open and before every sensitive action.
    if (!await isAppLockEnabled()) {
      await _remembered.clear();
      _databaseCredentialRemembered = false;
      return;
    }
    // SQLCipher's raw database key is the convenience credential. The vault
    // password is retained only in memory for explicit-password operations.
    final databaseCredential = await _accountStore?.databaseUnlockCredential();
    if (databaseCredential != null && _databaseCredentialRemembered) return;
    final credential = databaseCredential ?? password;
    await _remembered.write(credential, RememberedUnlock.biometric);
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

  Future<({bool authenticated, String? password})>
  _authenticateForUnlock() async {
    if (!await isAppLockEnabled()) {
      return (authenticated: true, password: null);
    }
    if (await _remembered.hasProtectedBiometricRecord()) {
      // The OS-protected read authenticates and releases the credential in
      // one operation. Never precede it with a separate local_auth prompt.
      final password = await _remembered.read(RememberedUnlock.biometric);
      return (authenticated: password != null, password: password);
    }
    // Platforms without protected storage still use the device challenge.
    return (
      authenticated: await authenticateBiometrics(),
      password: null,
    );
  }

  Future<bool> unlockWithPassword(
    Future<String?> Function() requestPassword,
  ) async {
    try {
      clearVaultKey();
      final epoch = _accountStore?.accessEpoch;
      final access = await _authenticateForUnlock();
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
  /// A verified password unlocks immediately and never performs the
  /// biometric-protected write.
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
      // Only after the password is verified is the vault considered open.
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

  Future<bool> unlockAccounts() async {
    try {
      clearVaultKey();
      final epoch = _accountStore?.accessEpoch;
      final access = await _authenticateForUnlock();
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
    // A leftover convenience record from an older app-lock setting must not
    // unlock a vault that now requires the password.
    if (!await isAppLockEnabled()) return false;
    final mode = await _unlockMode();
    if (!await _remembered.canRememberFor(mode)) return false;
    final saved = protectedPassword ?? await _remembered.read(mode);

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
    if (await store.usesSqlCipher() || saved == null) {
      await _rememberPassword(password);
    }
    if (epoch != store.accessEpoch) return false;
    _sessionPassword = password;
    return epoch == store.accessEpoch;
  }

  void _clearSession() {
    _sessionPassword = null;
    _databaseCredentialRemembered = false;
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

  /// Whether the app can be protected without the vault password: the phone's
  /// screen lock or biometrics.
  Future<bool> canProtectApp() => hasDeviceLock();

  Future<void> verifyVaultPassword(String password) async {
    final store = _accountStore;
    if (store == null) {
      throw StateError('Your vault password is unavailable.');
    }
    await store.verifyVaultPassword(password);
  }

  Future<bool> _authenticatePassword() async {
    try {
      return await _passwordConfirmation?.call() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate() async {
    // Without app lock the vault password is the only credential. The phone's
    // screen lock must not silently stand in for it.
    if (await isAppLockEnabled() && await hasDeviceLock()) {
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
    if (enabled) {
      // Enabling app lock on Android writes the protected credential, which
      // already authenticates the user.
      final password = await _passwordForChange();
      if (password != null && await _remembered.writeAuthenticates()) {
        return true;
      }
    }
    // App-lock changes verify with the phone's screen lock, or the vault
    // password when no device lock is available.
    if (await hasDeviceLock()) return authenticateBiometrics();
    if (await hasVaultPassword()) return _authenticatePassword();
    return false;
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
      if (enabled) {
        final password = await _passwordForChange();
        if (password != null) {
          // The protected write runs before the flag so a cancelled prompt
          // leaves the previous lock state intact.
          await _remembered.write(password, RememberedUnlock.biometric);
        }
        await _storage.write(key: _biometricKey, value: 'true');
      } else {
        // App lock off means the vault password is required again. Remove the
        // reusable credential before the flag so a failed delete cannot leave
        // a silently unlockable vault.
        await _remembered.clear();
        _databaseCredentialRemembered = false;
        await _storage.write(key: _biometricKey, value: 'false');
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
