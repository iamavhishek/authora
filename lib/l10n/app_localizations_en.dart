// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get copyWhenHidden => 'Copy when hidden';

  @override
  String get copyWhenHiddenSubtitle =>
      'Allow copying codes while hidden. Enabling requires authentication.';

  @override
  String get msgAuthCopyWhenHidden =>
      'Authenticate to enable copying hidden codes.';

  @override
  String get transferTitle => 'Export & import';

  @override
  String get transferSubtitle => 'Back up accounts or bring them into Authora';

  @override
  String get transferWarning =>
      'JSON, SQL, text and HTML exports are not encrypted. Choose .authora for password-encrypted backups. Anyone with a readable export can generate your codes. Keep it private. Stored PINs and accounts in Trash are not exported.';

  @override
  String get transferExport => 'Export accounts';

  @override
  String get transferJson => 'JSON backup';

  @override
  String get transferJsonHint =>
      'Restore accounts, tags, notes and token settings';

  @override
  String get transferSql => 'SQL backup';

  @override
  String get transferSqlHint =>
      'Authora tables with names, accounts and complete restore data';

  @override
  String get transferHtml => 'HTML document';

  @override
  String get transferHtmlHint =>
      'Printable names, account info and rendered QR codes · export only';

  @override
  String get transferImport => 'Import accounts';

  @override
  String get transferImportHint =>
      'Import .authora, Authora JSON or SQL backups. Existing accounts are kept; duplicate keys are skipped, including those in Trash.';

  @override
  String get transferChooseFile => 'Choose a backup file';

  @override
  String get transferDemo => 'Import demos';

  @override
  String get transferDemoHint =>
      'Download our exact structure, then replace the example data. Demo keys are public and must never be used for real accounts.';

  @override
  String get transferDemoJson => 'Demo JSON';

  @override
  String get transferDemoSql => 'Demo SQL';

  @override
  String get transferReview => 'Review import';

  @override
  String get transferReviewHint =>
      'Confirm to add these accounts and their tags. Nothing is replaced. No SQL commands will be executed.';

  @override
  String get transferConfirm => 'Confirm import';

  @override
  String get transferCancel => 'Cancel';

  @override
  String get transferSave => 'Authenticate & save';

  @override
  String get transferBusy => 'Working securely…';

  @override
  String get transferEmpty =>
      'This file has no accounts. Its tag catalog can still be imported.';

  @override
  String get transferSaved => 'Export saved. Keep this file private.';

  @override
  String get transferDemoSaved =>
      'Demo saved. Replace the example data before importing.';

  @override
  String get transferAuthRequired =>
      'Authentication is required. Try again to continue.';

  @override
  String get transferInvalid =>
      'Use a valid Authora .authora, JSON or SQL export (version 1).';

  @override
  String get transferTooLarge => 'Import files must be smaller than 5 MB.';

  @override
  String get transferNoAccounts => 'There are no accounts to export.';

  @override
  String get transferTooManyAccounts =>
      'A backup can hold at most 1,000 accounts.';

  @override
  String get transferAccountIdTooLong => 'An account ID is too long to export.';

  @override
  String get transferExportTooLarge =>
      'The backup is too large. Keep it under 5 MB.';

  @override
  String transferNotesTooLong(String issuer, String label) {
    return 'Notes for account $issuer ($label) are too long. Notes can be at most 10,000 characters.';
  }

  @override
  String get notesTooLong => 'Notes can be at most 10,000 characters.';

  @override
  String get transferFailed =>
      'Transfer failed. Check file permissions, unlock Authora and try again.';

  @override
  String transferImported(int added, int skipped) {
    return '$added accounts imported. $skipped duplicates skipped.';
  }

  @override
  String get appTitle => 'Authora';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceSection => 'Appearance';

  @override
  String get appTheme => 'App theme';

  @override
  String get appThemeSubtitle => 'Choose how Authora looks';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get accentColor => 'Accent color';

  @override
  String get showAllColors => 'Show all';

  @override
  String get accentDevice => 'Device';

  @override
  String get accentEmerald => 'Emerald';

  @override
  String get accentMint => 'Mint';

  @override
  String get accentCyan => 'Cyan';

  @override
  String get accentOcean => 'Ocean';

  @override
  String get accentIndigo => 'Indigo';

  @override
  String get accentViolet => 'Violet';

  @override
  String get accentPurple => 'Purple';

  @override
  String get accentMagenta => 'Magenta';

  @override
  String get accentSunset => 'Sunset';

  @override
  String get accentAmber => 'Amber';

  @override
  String get accentRose => 'Rose';

  @override
  String get accentCrimson => 'Crimson';

  @override
  String get securityPrivacySection => 'SECURITY & PRIVACY';

  @override
  String get requireDeviceAuth => 'App lock';

  @override
  String get requireDeviceAuthSubtitle =>
      'Use your screen lock or biometrics, or your app PIN, to open Authora';

  @override
  String get screenPrivacy => 'Screen privacy';

  @override
  String get screenPrivacyUnavailable =>
      'Screen privacy is unavailable on this platform';

  @override
  String get screenPrivacyIos => 'Hide Authora in the app switcher';

  @override
  String get screenPrivacyAndroid =>
      'Hide previews and block screenshots and recordings';

  @override
  String get hideCodes => 'Hide verification codes';

  @override
  String get hideCodesSubtitle => 'Display codes as ### ###';

  @override
  String get showNextCode => 'Show next code';

  @override
  String get showNextCodeSubtitle =>
      'Preview the code coming after the current one';

  @override
  String get dataSection => 'Data';

  @override
  String get trashSubtitle => 'Restore or permanently delete accounts';

  @override
  String get aboutSection => 'About';

  @override
  String get localEncryptedStorage => 'Local encrypted storage';

  @override
  String get localEncryptedStorageSubtitle => 'Secrets never leave this device';

  @override
  String versionNumber(String version) {
    return 'Version $version';
  }

  @override
  String get languageSection => 'Language';

  @override
  String get appLanguage => 'App language';

  @override
  String get appLanguageSubtitle => 'Choose your preferred language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNepali => 'Nepali';

  @override
  String get couldNotSaveSettings => 'Could not save settings.';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get verificationCodes => 'Verification codes';

  @override
  String get tapToCopy => 'Tap a code to copy it';

  @override
  String get tapToCopySubtitle =>
      'Tap the next code to copy it, or elsewhere for the current code. Enabling requires authentication.';

  @override
  String get msgAuthTapToCopy => 'Authenticate to enable tap to copy.';

  @override
  String get tapToCopySetting => 'Tap to copy';

  @override
  String get showAccountName => 'Show account name';

  @override
  String get showAccountNameSubtitle =>
      'Display the username or email below each code. Enabling requires authentication.';

  @override
  String get msgAuthShowAccountNames => 'Authenticate to show account names.';

  @override
  String get sortAccounts => 'Sort accounts';

  @override
  String get sortNameAsc => 'Name · A–Z';

  @override
  String get sortNameDesc => 'Name · Z–A';

  @override
  String get sortNewest => 'Added date · newest first';

  @override
  String get sortOldest => 'Added date · oldest first';

  @override
  String get accentForest => 'Forest';

  @override
  String get accentOlive => 'Olive';

  @override
  String get accentLime => 'Lime';

  @override
  String get accentTurquoise => 'Turquoise';

  @override
  String get accentSky => 'Sky';

  @override
  String get accentNavy => 'Navy';

  @override
  String get accentLavender => 'Lavender';

  @override
  String get accentCoral => 'Coral';

  @override
  String get accentCopper => 'Copper';

  @override
  String get accentSlate => 'Slate';

  @override
  String get searchAccounts => 'Search accounts';

  @override
  String get addAccount => 'Add account';

  @override
  String get changesSaved => 'Changes saved.';

  @override
  String get couldNotUpdateAccount => 'Could not update account.';

  @override
  String get showCodesInSettings =>
      'Show verification codes in Settings to copy.';

  @override
  String codeCopied(String issuer) {
    return '$issuer code copied';
  }

  @override
  String get codeCopyFailed => 'Could not copy the code. Try again.';

  @override
  String get generateToReveal => 'Generate a code to reveal it';

  @override
  String counterLabel(int counter) {
    return 'Counter $counter';
  }

  @override
  String get generateNextCode => 'Generate next code';

  @override
  String get forgetPin => 'Forget PIN';

  @override
  String get removeSavedPin => 'Remove saved PIN';

  @override
  String get removeSavedPinTitle => 'Remove saved PIN?';

  @override
  String get removeSavedPinBody =>
      'The app will ask for the PIN each time instead.';

  @override
  String get cancel => 'Cancel';

  @override
  String get remove => 'Remove';

  @override
  String get enterPinToReveal => 'Enter PIN to reveal the code';

  @override
  String get enterPinRequired => 'Enter the PIN';

  @override
  String get digitsOnly => 'Digits only';

  @override
  String get atLeast4Digits => 'At least 4 digits';

  @override
  String get atMost16Digits => 'At most 16 digits';

  @override
  String get pinHint => 'PIN';

  @override
  String get reveal => 'Reveal';

  @override
  String get savePinInVault => 'Save PIN in encrypted vault';

  @override
  String get enterPinFirst => 'Enter the PIN first.';

  @override
  String get savePinTitle => 'Save this PIN?';

  @override
  String get savePinBody =>
      'Anyone holding the unlocked vault will then be able to generate codes without knowing the PIN. The PIN is kept only inside the encrypted vault. You will authenticate with your device first.';

  @override
  String get savePin => 'Save PIN';

  @override
  String get resyncCounterAction => 'Resync counter…';

  @override
  String get resyncCounterTitle => 'Resync counter';

  @override
  String get enterNextCounter =>
      'Enter the next counter value from your provider.';

  @override
  String currentCounterEnterHigher(int counter) {
    return 'Current counter: $counter. Enter a higher value to skip ahead.';
  }

  @override
  String get counterField => 'Counter';

  @override
  String get allowBackward =>
      'Allow moving backwards (replay risk — requires device authentication)';

  @override
  String get save => 'Save';

  @override
  String get nextLabel => 'NEXT';

  @override
  String get moveToTrash => 'Move to Trash';

  @override
  String get noAccountsYet => 'No accounts yet';

  @override
  String get noAccountsBody =>
      'Scan a QR code or enter a setup key\nto create rotating verification codes.';

  @override
  String get addFirstAccount => 'Add your first account';

  @override
  String get onboardingSaveFailed => 'Could not save setup.';

  @override
  String get back => 'Back';

  @override
  String get continueAction => 'Continue';

  @override
  String get finishSetup => 'Finish setup';

  @override
  String pageOf(int current, int total) {
    return '$current of $total';
  }

  @override
  String get welcomeTitle => 'Your codes, without the clutter';

  @override
  String get onboardingSampleAccount => 'Sample account';

  @override
  String get onboardingSampleCode => 'Demo code · not for signing in';

  @override
  String get onboardingSettingsHint =>
      'You can change these anytime in Settings.';

  @override
  String get welcomeDesc => 'Secure verification codes for all your accounts.';

  @override
  String get addInSeconds => 'Add in seconds';

  @override
  String get addInSecondsSubtitle =>
      'Scan a QR code, choose an image, or enter a key.';

  @override
  String get alwaysReady => 'Always ready';

  @override
  String get alwaysReadySubtitle =>
      'Fresh verification codes, even when you are offline.';

  @override
  String get privateByDesign => 'Private by design';

  @override
  String get privateByDesignDesc =>
      'Your account keys stay encrypted on this device. No account or cloud required.';

  @override
  String get worksOffline => 'Works offline';

  @override
  String get worksOfflineSubtitle =>
      'Code generation never depends on a server.';

  @override
  String get deviceProtected => 'Device protected';

  @override
  String get deviceProtectedSubtitle =>
      'Use screen privacy and device authentication.';

  @override
  String get makeItYours => 'Make it yours';

  @override
  String get makeItYoursDesc =>
      'A few preferences to make Authora feel like yours.';

  @override
  String get setProtection => 'Protect your accounts';

  @override
  String get setProtectionDesc =>
      'Protect app access with your screen lock, biometrics, or an app PIN.';

  @override
  String get requireDeviceAuthOnboardingSubtitle =>
      'Use your screen lock or biometrics, or your app PIN, to open Authora';

  @override
  String get authoraLocked => 'Authora is locked';

  @override
  String get verifyIdentity => 'Verify your identity to view your codes.';

  @override
  String get authenticating => 'Authenticating…';

  @override
  String get retry => 'Retry';

  @override
  String get unlock => 'Unlock';

  @override
  String get authNotCompleted => 'Authentication was not completed.';

  @override
  String get couldNotLoadSecurity => 'Security settings could not be loaded.';

  @override
  String get unlockReason => 'Unlock Authora to view your verification codes';

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashUpdated => 'Trash updated.';

  @override
  String get couldNotUpdateTrash => 'Could not update Trash.';

  @override
  String get couldNotLoadTrash => 'Could not load Trash.';

  @override
  String get restoreAction => 'Restore';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get deletePermanentlyTitle => 'Delete permanently?';

  @override
  String deletePermanentlyBody(String issuer, String label) {
    return '$issuer ($label) and its secret cannot be recovered.';
  }

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get trashEmptyBody =>
      'Deleted accounts will appear here until you remove them permanently.';

  @override
  String get noQrInImage => 'No QR code found in that image.';

  @override
  String get couldNotOpenPhotos => 'Could not open your photos.';

  @override
  String get weakKeyTitle => 'Weak key';

  @override
  String importAnyway(String message) {
    return '$message\n\nImport it anyway?';
  }

  @override
  String get importWeakKey => 'Import weak key';

  @override
  String get addAnAccount => 'Add an account';

  @override
  String get secretStaysEncrypted =>
      'Your secret stays encrypted on this device';

  @override
  String get closeAction => 'Close';

  @override
  String get scanQr => 'Scan QR';

  @override
  String get setupKey => 'Setup key';

  @override
  String get saveAccount => 'Save account';

  @override
  String get editAccount => 'Edit account';

  @override
  String get qrCodeAction => 'Show QR code';

  @override
  String get addTagAction => 'Add tag';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get addNewTag => 'Add new';

  @override
  String get tagName => 'Tag name';

  @override
  String get tagSaveFailed => 'Could not save tags. Please try again.';

  @override
  String get tagsLoadFailed => 'Could not load tags. Tap to retry.';

  @override
  String get allTags => 'All';

  @override
  String get accountLayout => 'Account layout';

  @override
  String get showGridView => 'Grid view';

  @override
  String get showListView => 'List view';

  @override
  String get closeSearch => 'Close search';

  @override
  String get noMatchingAccounts => 'No matching accounts';

  @override
  String get tagsHint => 'Work, Personal (separate with commas)';

  @override
  String get notesLabel => 'Notes';

  @override
  String get qrCodeDescription =>
      'This QR code contains your setup key. Scan it to add this account on another device.';

  @override
  String get qrAuthRequired => 'Authenticate to show the setup QR code.';

  @override
  String get accountDetailsFailed => 'Could not open this account.';

  @override
  String get reviewService => 'Service';

  @override
  String get reviewAccount => 'Account';

  @override
  String get reviewType => 'Type';

  @override
  String get reviewAlgorithm => 'Algorithm';

  @override
  String get reviewDigits => 'Digits';

  @override
  String get reviewPeriod => 'Period';

  @override
  String get reviewCounter => 'Counter';

  @override
  String get standardLabel => 'Standard';

  @override
  String get readyToImport => 'Ready to import.';

  @override
  String get legacyFormat => 'Legacy format';

  @override
  String get keptForCompatibility => 'Kept for compatibility.';

  @override
  String get weakSecret => 'Weak secret';

  @override
  String get weakRecommended => 'This key is weaker than recommended.';

  @override
  String get importAction => 'Import';

  @override
  String get readingCode => 'Reading code…';

  @override
  String get placeQrInside => 'Place the QR code inside the frame';

  @override
  String get scanningOnlyDevice => 'Scanning happens only on your device';

  @override
  String get scanQrCode => 'Scan QR code';

  @override
  String get scanQrCodeSubtitle => 'Use your camera to scan a setup code';

  @override
  String get addFromGallery => 'Add from gallery';

  @override
  String get addFromGallerySubtitle => 'Choose a QR code image from your phone';

  @override
  String get enterSetupKey => 'Enter setup key';

  @override
  String get enterSetupKeySubtitle =>
      'Type the service details and secret manually';

  @override
  String get accountType => 'Account type';

  @override
  String get totpLabel => 'Time-based (TOTP)';

  @override
  String get hotpLabel => 'Counter-based (HOTP)';

  @override
  String get steamLabel => 'Steam Guard';

  @override
  String get enterServiceName => 'Enter the service name';

  @override
  String get serviceLabel => 'Service';

  @override
  String get serviceHint => 'GitHub, Dropbox, Microsoft…';

  @override
  String get enterAccountName => 'Enter the account name';

  @override
  String get accountNameLabel => 'Account name';

  @override
  String get accountNameHint => 'name@example.com';

  @override
  String get enterSetupKeyValidation => 'Enter the setup key';

  @override
  String get sharedSecret => 'Shared secret';

  @override
  String get setupKeyLabel => 'Setup key';

  @override
  String get steamHint => 'Steam shared secret';

  @override
  String get base32Hint => '8 or more Base32 characters';

  @override
  String get algorithmLabel => 'Algorithm';

  @override
  String get digitsLabel => 'Digits';

  @override
  String get periodSeconds => 'Period (seconds)';

  @override
  String get periodHint => '30';

  @override
  String get initialCounter => 'Initial counter';

  @override
  String get counterHint => '0';

  @override
  String get steamNotice =>
      'Steam Guard offline login codes only. Trade and market confirmations are not supported.';

  @override
  String get showSetupKey => 'Show setup key';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get hideSetupKey => 'Hide setup key';

  @override
  String get protectionShowCodes => 'Show codes';

  @override
  String get protectionEnablePreview => 'Enable preview';

  @override
  String get protectionDisable => 'Disable';

  @override
  String get disableDeviceAuthTitle => 'Turn off app lock?';

  @override
  String get disableScreenPrivacyTitle => 'Disable screen privacy?';

  @override
  String get showCodesTitle => 'Show verification codes?';

  @override
  String get showNextCodeTitle => 'Show the next code?';

  @override
  String get disableDeviceAuthBody =>
      'Anyone with access to your unlocked device could open Authora without verifying their identity.';

  @override
  String get disableScreenPrivacyIos =>
      'Your verification codes and account details may become visible in app-switcher previews.';

  @override
  String get disableScreenPrivacyAndroid =>
      'Your verification codes and account details may become visible in screenshots, screen recordings and app-switcher previews.';

  @override
  String get showCodesBody =>
      'Your current verification codes will be visible instead of masked. Someone looking at your screen could read and use a code before it expires.';

  @override
  String get showNextBody =>
      'Authora will preview the upcoming verification code before it becomes active. Someone looking at your screen could read it and use it when its turn begins.';

  @override
  String get needVerifyIdentity =>
      'You will need to verify your identity to continue.';

  @override
  String get keepProtection => 'Keep protection';

  @override
  String get msgCodeCopied => 'Code copied';

  @override
  String get msgSetupPinFirst =>
      'Set up a device PIN, fingerprint, or Face ID first.';

  @override
  String get msgAuthEnableLock => 'Authenticate to enable app lock.';

  @override
  String get msgAuthDisableLock => 'Authenticate to disable app lock.';

  @override
  String get msgAppLockEnabled => 'App lock enabled';

  @override
  String get msgAppLockDisabled => 'App lock disabled';

  @override
  String get msgAuthDisablePrivacy => 'Authenticate to disable screen privacy.';

  @override
  String get msgPrivacyEnabled => 'Screen privacy enabled';

  @override
  String get msgPrivacyDisabled => 'Screen privacy disabled';

  @override
  String get msgAuthShowCodes => 'Authenticate to show verification codes.';

  @override
  String get msgCodesHidden => 'Verification codes hidden';

  @override
  String get msgCodesVisible => 'Verification codes visible';

  @override
  String get msgAuthShowNext => 'Authenticate to show the next code.';

  @override
  String get msgNextEnabled => 'Next code preview enabled';

  @override
  String get msgNextDisabled => 'Next code preview disabled';

  @override
  String get msgOnboardingComplete => 'Onboarding complete';

  @override
  String get msgSecurityUpdateFailed =>
      'Security settings could not be updated.';

  @override
  String codeGenerated(int counter) {
    return 'Code generated for counter $counter.';
  }

  @override
  String get manageTags => 'Manage tags';

  @override
  String get manageTagsSubtitle => 'Create, rename and remove tags';

  @override
  String get renameTag => 'Rename tag';

  @override
  String get deleteTagTitle => 'Remove tag?';

  @override
  String get deleteTagBody =>
      'This tag will be removed from all accounts. Your accounts will stay in your vault.';

  @override
  String get noTagsYet => 'No tags yet';

  @override
  String get noTagsBody => 'Create tags to organize your accounts.';

  @override
  String get accountIcon => 'Account icon';

  @override
  String get changeIcon => 'Change icon';

  @override
  String get searchIcons => 'Search icons';

  @override
  String get automaticIcon => 'Automatic icon';

  @override
  String get noIconsFound => 'No icons found';

  @override
  String get accountInTrashTitle => 'Already in Trash';

  @override
  String accountInTrashBody(String issuer) {
    return '$issuer is in your Trash. Restore it to use it again.';
  }

  @override
  String get accountAlreadyAddedTitle => 'Already added';

  @override
  String get accountAlreadyAddedBody => 'This account is already in your list.';

  @override
  String get restoreFromTrashAction => 'Restore from Trash';

  @override
  String get moveToTrashTitle => 'Move to trash?';

  @override
  String moveToTrashBody(String issuer) {
    return 'Move $issuer to trash? You can restore it later.';
  }

  @override
  String get moveToTrashAction => 'Move to trash';

  @override
  String get brandIconsCredit => 'Brand icons';

  @override
  String get vaultPasswordTitle => 'Create your vault password';

  @override
  String get vaultPasswordRules =>
      'Use 8–64 characters with an uppercase letter, a lowercase letter, a number, and a special character.';

  @override
  String get vaultPasswordSetupHint =>
      'This password protects all your account keys and encrypted exports. Keep it safe: it cannot be recovered. On devices without an app PIN, screen lock, or biometrics, you must enter it each time you open Authora.';

  @override
  String get vaultPasswordUnlockHint =>
      'Enter the vault password you created during setup.';

  @override
  String get vaultPasswordOnboardingHint =>
      'Create a vault password when you finish setup. It protects every account key and your .authora exports.';

  @override
  String get vaultPasswordUnlockSubtitle =>
      'Enter your vault password to unlock your account keys.';

  @override
  String get deviceLockRemovedNotice =>
      'This phone no longer has a screen lock. Use your vault password, then set a screen lock or an app PIN.';

  @override
  String get confirmVaultPasswordTitle => 'Confirm vault password';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get passwordLabel => 'Password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get passwordMismatch => 'Passwords do not match.';

  @override
  String get createPasswordAction => 'Create password';

  @override
  String get decryptAction => 'Decrypt';

  @override
  String get protectExportTitle => 'Protect your export';

  @override
  String get encryptExportAction => 'Encrypt and export';

  @override
  String get exportPasswordHint =>
      'Keep this password: it is required to import this file on another device.';

  @override
  String get importPasswordHint =>
      'Enter the password used to encrypt this export.';

  @override
  String get encryptedTransferTitle => 'Encrypted .authora';

  @override
  String get encryptedTransferHint =>
      'Uses your vault password; enter it to import on another device';

  @override
  String get decryptTransferTitle => 'Decrypt .authora file';

  @override
  String get passwordChecklistLength => '8–64 characters';

  @override
  String get passwordChecklistUppercase => 'An uppercase letter (A–Z)';

  @override
  String get passwordChecklistLowercase => 'A lowercase letter (a–z)';

  @override
  String get passwordChecklistNumber => 'A number (0–9)';

  @override
  String get passwordChecklistSpecial => 'A special character (e.g. !@#)';

  @override
  String get passwordChecklistMatch => 'Passwords match';

  @override
  String get passwordRequirementsNotMet => 'Meet all password requirements.';

  @override
  String get vaultPasswordIncorrect =>
      'Password does not match. Try your vault password again.';

  @override
  String get biometricVaultUnlockTitle =>
      'Unlock vault with screen lock or biometrics';

  @override
  String get biometricVaultUnlockHint =>
      'Use screen lock or biometrics instead of entering your vault password.';

  @override
  String get biometricVaultUnlockUnavailable =>
      'Set up a screen lock or biometrics first.';

  @override
  String get pinCreateTitle => 'Create your app PIN';

  @override
  String get pinConfirmTitle => 'Confirm your PIN';

  @override
  String get pinEnterTitle => 'Enter your app PIN';

  @override
  String get pinSetupHint =>
      'Choose six digits to protect app access and sensitive settings.';

  @override
  String get pinUnlockHint => 'Use your Authora PIN to verify your identity.';

  @override
  String get pinMismatch => 'PINs do not match. Try again.';

  @override
  String get pinIncorrect => 'Incorrect PIN. Try again.';

  @override
  String get pinUnavailable =>
      'Could not verify or save the PIN. Please try again.';

  @override
  String pinRetryAfter(int seconds) {
    return 'Too many attempts. Try again in ${seconds}s.';
  }

  @override
  String pinRetryAfterMinutes(int minutes, int seconds) {
    return 'Too many attempts. Try again in ${minutes}m ${seconds}s.';
  }

  @override
  String pinDigitsEntered(int count) {
    return '$count of 6 PIN digits entered';
  }

  @override
  String get pinDeleteDigit => 'Delete last digit';

  @override
  String get pinSetTitle => 'Set app PIN';

  @override
  String get pinChangeTitle => 'Change app PIN';

  @override
  String get pinSettingHint =>
      'Unlock with a PIN, or use it as a fallback for your screen lock or biometrics.';

  @override
  String get pinRemoveTitle => 'Remove app PIN';

  @override
  String get pinRemoveHint =>
      'Remove the PIN. App lock stays on if a screen lock or biometrics are enabled.';

  @override
  String get appAuthenticationUnavailable =>
      'Set up a screen lock or biometrics, or set an app PIN, first.';

  @override
  String get deviceAuthPasswordNotice =>
      'Without a screen lock or app PIN, Authora asks for your vault password every time it needs to verify you or unlock.';

  @override
  String get useBiometrics => 'Use screen lock or biometrics';

  @override
  String get useBiometricsHint =>
      'Try your screen lock or biometrics first; keep your PIN as a fallback.';

  @override
  String get biometricSwitchFailed =>
      'Could not switch. Set up a screen lock or biometrics in device settings and complete both checks.';

  @override
  String get decryptingVault => 'Decrypting your vault…';

  @override
  String get securingVault => 'Securing your vault…';

  @override
  String get securingVaultHint =>
      'Creating your password protection. This may take a few seconds.';

  @override
  String get decryptingVaultHint => 'Preparing your accounts securely.';

  @override
  String get onlineServiceIcons => 'Online service icons';

  @override
  String get onlineServiceIconsDescription =>
      'Download logos from thesvg.org. This shares service names and your IP address. Off uses initials.';

  @override
  String get usePin => 'Use PIN';

  @override
  String get useVaultPassword => 'Use vault password';

  @override
  String get transferText => 'Plain text (.txt)';

  @override
  String get transferTextHint =>
      'One otpauth URI per line, with account tags and notes';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noMatchingAccountsHint =>
      'Try another name or clear your search and tags.';

  @override
  String get accountsLoadFailed => 'Could not load accounts';

  @override
  String get accountsLoadFailedHint => 'Try again to open your vault.';

  @override
  String codeExpiresIn(int seconds) {
    return 'Refreshes in $seconds seconds';
  }

  @override
  String secondsShort(int seconds) {
    return '${seconds}s';
  }

  @override
  String get scanQrHint => 'Scan the QR code shown by your service.';

  @override
  String get galleryQrHint => 'Choose a saved QR code or screenshot.';

  @override
  String get manualKeyHint => 'Type or paste a setup key.';

  @override
  String get securitySection => 'Security';

  @override
  String get biometricsTitle => 'Screen lock or biometrics';

  @override
  String get biometricsSettingHint =>
      'Use your screen lock, fingerprint, or face to unlock Authora.';

  @override
  String get appPinTitle => 'App PIN';

  @override
  String get pinManageHint => 'Change or remove your app PIN.';

  @override
  String get privacySection => 'Privacy';

  @override
  String get codesDisplaySection => 'Codes & display';

  @override
  String get recommendedBackup => 'Recommended for backups';

  @override
  String get otherExportFormats => 'Other export formats';

  @override
  String get readableExportHint =>
      'These files are readable without a password. Keep them private.';

  @override
  String get removePinWithoutDeviceLockTitle => 'Remove app PIN?';

  @override
  String get removePinWithoutDeviceLockMessage =>
      'This device has no screen lock. Without the app PIN, you will need your vault password every time you open Authora. The encrypted database stays protected.';

  @override
  String get removePinSwitchToScreenLockTitle => 'Remove app PIN?';

  @override
  String get removePinSwitchToScreenLockMessage =>
      'App lock stays on. After you remove the PIN, unlock Authora with your phone\'s screen lock or biometrics.';

  @override
  String get appLockExplanation =>
      'App lock is on when your screen lock or biometrics, or an app PIN, is enabled.';

  @override
  String get vaultMissingTitle => 'Saved accounts not found';

  @override
  String get vaultMissingExplanation =>
      'The encrypted database for this install is missing, so saved accounts cannot be opened here. Set up Authora again, then restore your accounts from a .authora backup.';

  @override
  String get vaultMissingError =>
      'Your saved accounts are unavailable on this install.';

  @override
  String get vaultResetAction => 'Reset Authora';

  @override
  String get vaultResetConfirmTitle => 'Reset Authora?';

  @override
  String get vaultResetConfirmMessage =>
      'Your saved accounts are gone from this install because the encrypted database does not exist. This only clears the leftover security settings so Authora can be set up again. You can restore your accounts from a .authora backup afterwards.';

  @override
  String get vaultResetConfirmAction => 'Reset and set up again';

  @override
  String get accountMenuManageSection => 'Manage';

  @override
  String get accountMenuShareSection => 'Share';

  @override
  String get accountMenuDangerSection => 'Danger';

  @override
  String get transferExportSection => 'Export';

  @override
  String get transferImportSection => 'Import';
}
