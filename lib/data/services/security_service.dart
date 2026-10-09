import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/core/branding/launcher_icon_palette.dart';
import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/l10n/app_localizations_en.dart';
import 'package:auth_app/l10n/app_localizations_ne.dart';

class SecurityService {
  static bool get supportsLauncherIconSync =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);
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
  static const _screenPrivacyKey = 'authly.screen_privacy.enabled';
  static const _hideCodesKey = 'authly.hide_codes.enabled';
  static const _showNextCodeKey = 'authly.show_next_code.enabled';
  static const _tapToCopyKey = 'authly.tap_to_copy.enabled';
  static const _showAccountNameKey = 'authly.show_account_name.enabled';
  static const _accountSortKey = 'authly.account_sort';
  static const _gridViewKey = 'authly.accounts.grid_view';
  static const _themeModeKey = 'authly.theme_mode';
  static const _accentColorKey = 'authly.accent_color';
  static const _launcherIconSyncKey = 'authly.launcher_icon.sync';
  static const _localeKey = 'authly.locale';
  static const _onboardingCompleteKey = 'authly.onboarding.complete';
  static const _securityChannel = MethodChannel('authly/security');
  final FlutterSecureStorage _storage;
  final LocalAuthentication _localAuthentication;
  final NativeInteractionTracker _nativeInteractionTracker;
  final SecureAccountStore? _accountStore;
  Future<void> _iconUpdates = Future<void>.value();

  Future<bool> isAppLockEnabled() async =>
      await _storage.read(key: _appLockKey) == 'true' ||
      await _accountStore?.requiresAuthentication() == true;

  Future<bool> unlockAccounts() async {
    try {
      _accountStore?.clearVaultKey();
      if (await _accountStore?.requiresAuthentication() == true) {
        // On mobile the OS gates the vault-key read itself (biometric
        // keychain protection). macOS keys carry no access control — that
        // would require the Keychain Sharing entitlement — so challenge
        // explicitly before unwrapping them.
        if (!kIsWeb &&
            defaultTargetPlatform == TargetPlatform.macOS &&
            !await authenticate()) {
          return false;
        }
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

  Future<bool> isLauncherIconSyncEnabled() async =>
      await _storage.read(key: _launcherIconSyncKey) == 'true';

  Future<bool> _setLauncherIcon(String accent, bool enabled) async {
    if (!supportsLauncherIconSync) return false;
    final deviceColor = enabled && accent == 'system'
        ? await deviceAccent()
        : null;
    final name = enabled
        ? LauncherIconPalette.resolve(accent, deviceColor)
        : 'default';
    final arguments = <String, Object>{'name': name};
    if (defaultTargetPlatform == TargetPlatform.macOS && enabled) {
      final logo = await rootBundle.load('assets/branding/tokn-foreground.png');
      arguments['image'] = logo.buffer.asUint8List(
        logo.offsetInBytes,
        logo.lengthInBytes,
      );
      arguments['color'] = deviceColor ?? LauncherIconPalette.colors[name]!;
    }
    final changed = await _nativeInteractionTracker.run(
      () => _securityChannel.invokeMethod<bool>('setLauncherIcon', arguments),
    );
    return changed == true;
  }

  Future<void> _reopenAfterIconChange(bool changed) async {
    if (!changed || defaultTargetPlatform != TargetPlatform.android) return;
    await _securityChannel.invokeMethod<void>('reopenAfterIconChange');
  }

  Future<void> restoreLauncherIcon() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.macOS) return;
    try {
      await _queueIconUpdate(() async {
        await _setLauncherIcon(
          await accentColor(),
          await isLauncherIconSyncEnabled(),
        );
      });
    } catch (error) {
      // A Dock customization failure must not prevent loading the vault.
      debugPrint('Could not restore the Dock icon: $error');
    }
  }

  // Accent changes and the sync switch must reach native code in order.
  Future<void> _queueIconUpdate(Future<void> Function() action) {
    final update = _iconUpdates.then((_) => action());
    _iconUpdates = update.then<void>((_) {}, onError: (Object error) {});
    return update;
  }

  Future<void> setLauncherIconSyncEnabled(bool enabled) =>
      _queueIconUpdate(() async {
        if (!supportsLauncherIconSync) {
          throw UnsupportedError('Launcher icon switching is unavailable.');
        }
        final oldEnabled = await isLauncherIconSyncEnabled();
        final accent = await accentColor();
        final changed = await _setLauncherIcon(accent, enabled);
        try {
          await _storage.write(
            key: _launcherIconSyncKey,
            value: enabled.toString(),
          );
        } catch (_) {
          await _setLauncherIcon(accent, oldEnabled);
          rethrow;
        }
        await _reopenAfterIconChange(changed);
      });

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

  Future<void> setAccentColor(String color) => _queueIconUpdate(() async {
    final sync = supportsLauncherIconSync && await isLauncherIconSyncEnabled();
    final previous = await accentColor();
    final changed = sync && await _setLauncherIcon(color, true);
    try {
      await _storage.write(key: _accentColorKey, value: color);
    } catch (_) {
      if (sync) await _setLauncherIcon(previous, true);
      rethrow;
    }
    await _reopenAfterIconChange(changed);
  });

  Future<void> setLocaleCode(String code) =>
      _storage.write(key: _localeKey, value: code);

  Future<void> setOnboardingComplete() =>
      _storage.write(key: _onboardingCompleteKey, value: 'true');
}
