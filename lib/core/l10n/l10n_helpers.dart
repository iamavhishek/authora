import 'package:authora/data/services/security_service.dart';
import 'package:authora/l10n/app_localizations.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Nullable-safe accessor: falls back to English when no localization
/// delegate is in the tree (e.g. widget tests pumping bare MaterialApp).
extension L10nContext on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEn();
}

/// Maps stored locale codes to [Locale]. 'system' (or anything unknown)
/// returns null so the platform locale resolves the app language.
Locale? resolveAppLocale(String code) => switch (code) {
  'en' => const Locale('en'),
  'ne' => const Locale('ne'),
  _ => null,
};

/// Localized variant of [SecurityService.screenPrivacyDescription].
String localizedScreenPrivacyDescription(AppLocalizations l10n) {
  if (!SecurityService.supportsScreenPrivacy) {
    return l10n.screenPrivacyUnavailable;
  }
  return defaultTargetPlatform == TargetPlatform.iOS
      ? l10n.screenPrivacyIos
      : l10n.screenPrivacyAndroid;
}

/// Localizes known English bloc/snackbar messages at display time.
///
/// Blocs keep emitting stable English strings (covered by unit tests);
/// UI layers run them through here so Nepali users see translated
/// snackbars. Unknown or parameterized domain messages fall through
/// unchanged.
String localizeMessage(AppLocalizations l10n, String? message) {
  if (message == null || message.isEmpty) return l10n.changesSaved;
  switch (message) {
    case 'Set an app PIN or enroll biometrics first.':
      return l10n.appAuthenticationUnavailable;
    case 'Changes saved.':
      return l10n.changesSaved;
    case 'Could not update account.':
      return l10n.couldNotUpdateAccount;
    case 'Could not save settings.':
      return l10n.couldNotSaveSettings;
    case 'Could not save setup.':
      return l10n.onboardingSaveFailed;
    case 'Trash updated.':
      return l10n.trashUpdated;
    case 'Could not update Trash.':
      return l10n.couldNotUpdateTrash;
    case 'Could not load Trash.':
      return l10n.couldNotLoadTrash;
    case 'Security settings could not be loaded.':
      return l10n.couldNotLoadSecurity;
    case 'Code copied':
      return l10n.msgCodeCopied;
    case 'Set up a device PIN, fingerprint, or Face ID first.':
      return l10n.msgSetupPinFirst;
    case 'Authenticate to enable app lock.':
      return l10n.msgAuthEnableLock;
    case 'Authenticate to disable app lock.':
      return l10n.msgAuthDisableLock;
    case 'App lock enabled':
      return l10n.msgAppLockEnabled;
    case 'App lock disabled':
      return l10n.msgAppLockDisabled;
    case 'Authenticate to disable screen privacy.':
      return l10n.msgAuthDisablePrivacy;
    case 'Screen privacy enabled':
      return l10n.msgPrivacyEnabled;
    case 'Screen privacy disabled':
      return l10n.msgPrivacyDisabled;
    case 'Authenticate to show verification codes.':
      return l10n.msgAuthShowCodes;
    case 'Verification codes hidden':
      return l10n.msgCodesHidden;
    case 'Verification codes visible':
      return l10n.msgCodesVisible;
    case 'Authenticate to enable copying hidden codes.':
      return l10n.msgAuthCopyWhenHidden;
    case 'Authenticate to enable tap to copy.':
      return l10n.msgAuthTapToCopy;
    case 'Authenticate to show account names.':
      return l10n.msgAuthShowAccountNames;
    case 'Authenticate to show the next code.':
      return l10n.msgAuthShowNext;
    case 'Next code preview enabled':
      return l10n.msgNextEnabled;
    case 'Next code preview disabled':
      return l10n.msgNextDisabled;
    case 'Onboarding complete':
      return l10n.msgOnboardingComplete;
    case 'Security settings could not be updated.':
      return l10n.msgSecurityUpdateFailed;
    case 'Account moved to Trash.':
      return l10n.trashUpdated;
    case 'Account restored.':
      return l10n.restoreAction;
    case 'Account permanently deleted.':
      return l10n.deletePermanently;
    case 'Account updated.':
      return l10n.changesSaved;
    case 'Counter updated.':
      return l10n.changesSaved;
    case 'PIN saved in the encrypted vault.':
      return l10n.savePin;
    case 'Stored PIN removed.':
      return l10n.removeSavedPin;
    case 'The change could not be saved.':
      return l10n.couldNotUpdateAccount;
    case 'The code could not be generated.':
      return l10n.couldNotUpdateAccount;
    case 'Notes can be at most 10,000 characters.':
      return l10n.notesTooLong;
    case 'A backup can hold at most 1,000 accounts.':
      return l10n.transferTooManyAccounts;
    case 'An account ID is too long to export.':
      return l10n.transferAccountIdTooLong;
    case 'The backup is too large. Keep it under 5 MB.':
      return l10n.transferExportTooLarge;
    case 'Incorrect vault password.':
      return l10n.vaultPasswordIncorrect;
    case 'Your saved accounts are unavailable on this install.':
      return l10n.vaultMissingError;
  }
  final notesTooLong = RegExp(
    r'^Notes for account (.*) \((.*)\) are too long\. Notes can be at most '
    r'10,000 characters\.$',
  ).firstMatch(message);
  if (notesTooLong != null) {
    return l10n.transferNotesTooLong(
      notesTooLong.group(1)!,
      notesTooLong.group(2)!,
    );
  }
  final generated = RegExp(r'^Code generated for counter (\d+)\.$')
      .firstMatch(message);
  if (generated != null) {
    return l10n.codeGenerated(int.parse(generated.group(1)!));
  }
  return message;
}
