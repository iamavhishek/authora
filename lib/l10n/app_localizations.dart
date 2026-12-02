// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ne'),
  ];

  /// No description provided for @copyWhenHidden.
  ///
  /// In en, this message translates to:
  /// **'Copy when hidden'**
  String get copyWhenHidden;

  /// No description provided for @copyWhenHiddenSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Allow copying codes while hidden. Enabling requires authentication.'**
  String get copyWhenHiddenSubtitle;

  /// No description provided for @msgAuthCopyWhenHidden.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to enable copying hidden codes.'**
  String get msgAuthCopyWhenHidden;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Export & import'**
  String get transferTitle;

  /// No description provided for @transferSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Back up accounts or bring them into Authora'**
  String get transferSubtitle;

  /// No description provided for @transferWarning.
  ///
  /// In en, this message translates to:
  /// **'JSON, SQL, text and HTML exports are not encrypted. Choose .authora for password-encrypted backups. Anyone with a readable export can generate your codes. Keep it private. Stored PINs and accounts in Trash are not exported.'**
  String get transferWarning;

  /// No description provided for @transferExport.
  ///
  /// In en, this message translates to:
  /// **'Export accounts'**
  String get transferExport;

  /// No description provided for @transferJson.
  ///
  /// In en, this message translates to:
  /// **'JSON backup'**
  String get transferJson;

  /// No description provided for @transferJsonHint.
  ///
  /// In en, this message translates to:
  /// **'Restore accounts, tags, notes and token settings'**
  String get transferJsonHint;

  /// No description provided for @transferSql.
  ///
  /// In en, this message translates to:
  /// **'SQL backup'**
  String get transferSql;

  /// No description provided for @transferSqlHint.
  ///
  /// In en, this message translates to:
  /// **'Authora tables with names, accounts and complete restore data'**
  String get transferSqlHint;

  /// No description provided for @transferHtml.
  ///
  /// In en, this message translates to:
  /// **'HTML document'**
  String get transferHtml;

  /// No description provided for @transferHtmlHint.
  ///
  /// In en, this message translates to:
  /// **'Printable names, account info and rendered QR codes · export only'**
  String get transferHtmlHint;

  /// No description provided for @transferImport.
  ///
  /// In en, this message translates to:
  /// **'Import accounts'**
  String get transferImport;

  /// No description provided for @transferImportHint.
  ///
  /// In en, this message translates to:
  /// **'Import .authora, Authora JSON or SQL backups. Existing accounts are kept; duplicate keys are skipped, including those in Trash.'**
  String get transferImportHint;

  /// No description provided for @transferChooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a backup file'**
  String get transferChooseFile;

  /// No description provided for @transferDemo.
  ///
  /// In en, this message translates to:
  /// **'Import demos'**
  String get transferDemo;

  /// No description provided for @transferDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Download our exact structure, then replace the example data. Demo keys are public and must never be used for real accounts.'**
  String get transferDemoHint;

  /// No description provided for @transferDemoJson.
  ///
  /// In en, this message translates to:
  /// **'Demo JSON'**
  String get transferDemoJson;

  /// No description provided for @transferDemoSql.
  ///
  /// In en, this message translates to:
  /// **'Demo SQL'**
  String get transferDemoSql;

  /// No description provided for @transferReview.
  ///
  /// In en, this message translates to:
  /// **'Review import'**
  String get transferReview;

  /// No description provided for @transferReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm to add these accounts and their tags. Nothing is replaced. No SQL commands will be executed.'**
  String get transferReviewHint;

  /// No description provided for @transferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm import'**
  String get transferConfirm;

  /// No description provided for @transferCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get transferCancel;

  /// No description provided for @transferSave.
  ///
  /// In en, this message translates to:
  /// **'Authenticate & save'**
  String get transferSave;

  /// No description provided for @transferBusy.
  ///
  /// In en, this message translates to:
  /// **'Working securely…'**
  String get transferBusy;

  /// No description provided for @transferEmpty.
  ///
  /// In en, this message translates to:
  /// **'This file has no accounts. Its tag catalog can still be imported.'**
  String get transferEmpty;

  /// No description provided for @transferSaved.
  ///
  /// In en, this message translates to:
  /// **'Export saved. Keep this file private.'**
  String get transferSaved;

  /// No description provided for @transferDemoSaved.
  ///
  /// In en, this message translates to:
  /// **'Demo saved. Replace the example data before importing.'**
  String get transferDemoSaved;

  /// No description provided for @transferAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'Authentication is required. Try again to continue.'**
  String get transferAuthRequired;

  /// No description provided for @transferInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use a valid Authora .authora, JSON or SQL export (version 1).'**
  String get transferInvalid;

  /// No description provided for @transferTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Import files must be smaller than 5 MB.'**
  String get transferTooLarge;

  /// No description provided for @transferNoAccounts.
  ///
  /// In en, this message translates to:
  /// **'There are no accounts to export.'**
  String get transferNoAccounts;

  /// No description provided for @transferTooManyAccounts.
  ///
  /// In en, this message translates to:
  /// **'A backup can hold at most 1,000 accounts.'**
  String get transferTooManyAccounts;

  /// No description provided for @transferAccountIdTooLong.
  ///
  /// In en, this message translates to:
  /// **'An account ID is too long to export.'**
  String get transferAccountIdTooLong;

  /// No description provided for @transferExportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The backup is too large. Keep it under 5 MB.'**
  String get transferExportTooLarge;

  /// Export validation names the account with over-long notes
  ///
  /// In en, this message translates to:
  /// **'Notes for account {issuer} ({label}) are too long. Notes can be at most 10,000 characters.'**
  String transferNotesTooLong(String issuer, String label);

  /// No description provided for @notesTooLong.
  ///
  /// In en, this message translates to:
  /// **'Notes can be at most 10,000 characters.'**
  String get notesTooLong;

  /// No description provided for @transferFailed.
  ///
  /// In en, this message translates to:
  /// **'Transfer failed. Check file permissions, unlock Authora and try again.'**
  String get transferFailed;

  /// No description provided for @transferImported.
  ///
  /// In en, this message translates to:
  /// **'{added} accounts imported. {skipped} duplicates skipped.'**
  String transferImported(int added, int skipped);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Authora'**
  String get appTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceSection.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceSection;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App theme'**
  String get appTheme;

  /// No description provided for @appThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how Authora looks'**
  String get appThemeSubtitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @showAllColors.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAllColors;

  /// No description provided for @accentDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get accentDevice;

  /// No description provided for @accentEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get accentEmerald;

  /// No description provided for @accentMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get accentMint;

  /// No description provided for @accentCyan.
  ///
  /// In en, this message translates to:
  /// **'Cyan'**
  String get accentCyan;

  /// No description provided for @accentOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get accentOcean;

  /// No description provided for @accentIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get accentIndigo;

  /// No description provided for @accentViolet.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get accentViolet;

  /// No description provided for @accentPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get accentPurple;

  /// No description provided for @accentMagenta.
  ///
  /// In en, this message translates to:
  /// **'Magenta'**
  String get accentMagenta;

  /// No description provided for @accentSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get accentSunset;

  /// No description provided for @accentAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get accentAmber;

  /// No description provided for @accentRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get accentRose;

  /// No description provided for @accentCrimson.
  ///
  /// In en, this message translates to:
  /// **'Crimson'**
  String get accentCrimson;

  /// No description provided for @securityPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'SECURITY & PRIVACY'**
  String get securityPrivacySection;

  /// No description provided for @requireDeviceAuth.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get requireDeviceAuth;

  /// No description provided for @requireDeviceAuthSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your screen lock or biometrics, or your app PIN, to open Authora'**
  String get requireDeviceAuthSubtitle;

  /// No description provided for @screenPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Screen privacy'**
  String get screenPrivacy;

  /// No description provided for @screenPrivacyUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Screen privacy is unavailable on this platform'**
  String get screenPrivacyUnavailable;

  /// No description provided for @screenPrivacyIos.
  ///
  /// In en, this message translates to:
  /// **'Hide Authora in the app switcher'**
  String get screenPrivacyIos;

  /// No description provided for @screenPrivacyAndroid.
  ///
  /// In en, this message translates to:
  /// **'Hide previews and block screenshots and recordings'**
  String get screenPrivacyAndroid;

  /// No description provided for @hideCodes.
  ///
  /// In en, this message translates to:
  /// **'Hide verification codes'**
  String get hideCodes;

  /// No description provided for @hideCodesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display codes as ### ###'**
  String get hideCodesSubtitle;

  /// No description provided for @showNextCode.
  ///
  /// In en, this message translates to:
  /// **'Show next code'**
  String get showNextCode;

  /// No description provided for @showNextCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Preview the code coming after the current one'**
  String get showNextCodeSubtitle;

  /// No description provided for @dataSection.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get dataSection;

  /// No description provided for @trashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore or permanently delete accounts'**
  String get trashSubtitle;

  /// No description provided for @aboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutSection;

  /// No description provided for @localEncryptedStorage.
  ///
  /// In en, this message translates to:
  /// **'Local encrypted storage'**
  String get localEncryptedStorage;

  /// No description provided for @localEncryptedStorageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secrets never leave this device'**
  String get localEncryptedStorageSubtitle;

  /// No description provided for @versionNumber.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionNumber(String version);

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @appLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred language'**
  String get appLanguageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageNepali.
  ///
  /// In en, this message translates to:
  /// **'Nepali'**
  String get languageNepali;

  /// No description provided for @couldNotSaveSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not save settings.'**
  String get couldNotSaveSettings;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @verificationCodes.
  ///
  /// In en, this message translates to:
  /// **'Verification codes'**
  String get verificationCodes;

  /// No description provided for @tapToCopy.
  ///
  /// In en, this message translates to:
  /// **'Tap a code to copy it'**
  String get tapToCopy;

  /// No description provided for @tapToCopySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the next code to copy it, or elsewhere for the current code. Enabling requires authentication.'**
  String get tapToCopySubtitle;

  /// No description provided for @msgAuthTapToCopy.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to enable tap to copy.'**
  String get msgAuthTapToCopy;

  /// No description provided for @tapToCopySetting.
  ///
  /// In en, this message translates to:
  /// **'Tap to copy'**
  String get tapToCopySetting;

  /// No description provided for @showAccountName.
  ///
  /// In en, this message translates to:
  /// **'Show account name'**
  String get showAccountName;

  /// No description provided for @showAccountNameSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display the username or email below each code. Enabling requires authentication.'**
  String get showAccountNameSubtitle;

  /// No description provided for @msgAuthShowAccountNames.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to show account names.'**
  String get msgAuthShowAccountNames;

  /// No description provided for @sortAccounts.
  ///
  /// In en, this message translates to:
  /// **'Sort accounts'**
  String get sortAccounts;

  /// No description provided for @sortNameAsc.
  ///
  /// In en, this message translates to:
  /// **'Name · A–Z'**
  String get sortNameAsc;

  /// No description provided for @sortNameDesc.
  ///
  /// In en, this message translates to:
  /// **'Name · Z–A'**
  String get sortNameDesc;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Added date · newest first'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Added date · oldest first'**
  String get sortOldest;

  /// No description provided for @accentForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get accentForest;

  /// No description provided for @accentOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get accentOlive;

  /// No description provided for @accentLime.
  ///
  /// In en, this message translates to:
  /// **'Lime'**
  String get accentLime;

  /// No description provided for @accentTurquoise.
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get accentTurquoise;

  /// No description provided for @accentSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get accentSky;

  /// No description provided for @accentNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get accentNavy;

  /// No description provided for @accentLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get accentLavender;

  /// No description provided for @accentCoral.
  ///
  /// In en, this message translates to:
  /// **'Coral'**
  String get accentCoral;

  /// No description provided for @accentCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get accentCopper;

  /// No description provided for @accentSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get accentSlate;

  /// No description provided for @searchAccounts.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get searchAccounts;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get addAccount;

  /// No description provided for @changesSaved.
  ///
  /// In en, this message translates to:
  /// **'Changes saved.'**
  String get changesSaved;

  /// No description provided for @couldNotUpdateAccount.
  ///
  /// In en, this message translates to:
  /// **'Could not update account.'**
  String get couldNotUpdateAccount;

  /// No description provided for @showCodesInSettings.
  ///
  /// In en, this message translates to:
  /// **'Show verification codes in Settings to copy.'**
  String get showCodesInSettings;

  /// Snackbar confirming a code was copied
  ///
  /// In en, this message translates to:
  /// **'{issuer} code copied'**
  String codeCopied(String issuer);

  /// No description provided for @codeCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy the code. Try again.'**
  String get codeCopyFailed;

  /// No description provided for @generateToReveal.
  ///
  /// In en, this message translates to:
  /// **'Generate a code to reveal it'**
  String get generateToReveal;

  /// HOTP counter label
  ///
  /// In en, this message translates to:
  /// **'Counter {counter}'**
  String counterLabel(int counter);

  /// No description provided for @generateNextCode.
  ///
  /// In en, this message translates to:
  /// **'Generate next code'**
  String get generateNextCode;

  /// No description provided for @forgetPin.
  ///
  /// In en, this message translates to:
  /// **'Forget PIN'**
  String get forgetPin;

  /// No description provided for @removeSavedPin.
  ///
  /// In en, this message translates to:
  /// **'Remove saved PIN'**
  String get removeSavedPin;

  /// No description provided for @removeSavedPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove saved PIN?'**
  String get removeSavedPinTitle;

  /// No description provided for @removeSavedPinBody.
  ///
  /// In en, this message translates to:
  /// **'The app will ask for the PIN each time instead.'**
  String get removeSavedPinBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @enterPinToReveal.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN to reveal the code'**
  String get enterPinToReveal;

  /// No description provided for @enterPinRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN'**
  String get enterPinRequired;

  /// No description provided for @digitsOnly.
  ///
  /// In en, this message translates to:
  /// **'Digits only'**
  String get digitsOnly;

  /// No description provided for @atLeast4Digits.
  ///
  /// In en, this message translates to:
  /// **'At least 4 digits'**
  String get atLeast4Digits;

  /// No description provided for @atMost16Digits.
  ///
  /// In en, this message translates to:
  /// **'At most 16 digits'**
  String get atMost16Digits;

  /// No description provided for @pinHint.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pinHint;

  /// No description provided for @reveal.
  ///
  /// In en, this message translates to:
  /// **'Reveal'**
  String get reveal;

  /// No description provided for @savePinInVault.
  ///
  /// In en, this message translates to:
  /// **'Save PIN in encrypted vault'**
  String get savePinInVault;

  /// No description provided for @enterPinFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN first.'**
  String get enterPinFirst;

  /// No description provided for @savePinTitle.
  ///
  /// In en, this message translates to:
  /// **'Save this PIN?'**
  String get savePinTitle;

  /// No description provided for @savePinBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone holding the unlocked vault will then be able to generate codes without knowing the PIN. The PIN is kept only inside the encrypted vault. You will authenticate with your device first.'**
  String get savePinBody;

  /// No description provided for @savePin.
  ///
  /// In en, this message translates to:
  /// **'Save PIN'**
  String get savePin;

  /// No description provided for @resyncCounterAction.
  ///
  /// In en, this message translates to:
  /// **'Resync counter…'**
  String get resyncCounterAction;

  /// No description provided for @resyncCounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Resync counter'**
  String get resyncCounterTitle;

  /// No description provided for @enterNextCounter.
  ///
  /// In en, this message translates to:
  /// **'Enter the next counter value from your provider.'**
  String get enterNextCounter;

  /// Resync hint with current counter
  ///
  /// In en, this message translates to:
  /// **'Current counter: {counter}. Enter a higher value to skip ahead.'**
  String currentCounterEnterHigher(int counter);

  /// No description provided for @counterField.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get counterField;

  /// No description provided for @allowBackward.
  ///
  /// In en, this message translates to:
  /// **'Allow moving backwards (replay risk — requires device authentication)'**
  String get allowBackward;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @nextLabel.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get nextLabel;

  /// No description provided for @moveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to Trash'**
  String get moveToTrash;

  /// No description provided for @noAccountsYet.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get noAccountsYet;

  /// No description provided for @noAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code or enter a setup key\nto create rotating verification codes.'**
  String get noAccountsBody;

  /// No description provided for @addFirstAccount.
  ///
  /// In en, this message translates to:
  /// **'Add your first account'**
  String get addFirstAccount;

  /// No description provided for @onboardingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save setup.'**
  String get onboardingSaveFailed;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @finishSetup.
  ///
  /// In en, this message translates to:
  /// **'Finish setup'**
  String get finishSetup;

  /// Onboarding page indicator
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String pageOf(int current, int total);

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your codes, without the clutter'**
  String get welcomeTitle;

  /// No description provided for @onboardingSampleAccount.
  ///
  /// In en, this message translates to:
  /// **'Sample account'**
  String get onboardingSampleAccount;

  /// No description provided for @onboardingSampleCode.
  ///
  /// In en, this message translates to:
  /// **'Demo code · not for signing in'**
  String get onboardingSampleCode;

  /// No description provided for @onboardingSettingsHint.
  ///
  /// In en, this message translates to:
  /// **'You can change these anytime in Settings.'**
  String get onboardingSettingsHint;

  /// No description provided for @welcomeDesc.
  ///
  /// In en, this message translates to:
  /// **'Secure verification codes for all your accounts.'**
  String get welcomeDesc;

  /// No description provided for @addInSeconds.
  ///
  /// In en, this message translates to:
  /// **'Add in seconds'**
  String get addInSeconds;

  /// No description provided for @addInSecondsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan a QR code, choose an image, or enter a key.'**
  String get addInSecondsSubtitle;

  /// No description provided for @alwaysReady.
  ///
  /// In en, this message translates to:
  /// **'Always ready'**
  String get alwaysReady;

  /// No description provided for @alwaysReadySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fresh verification codes, even when you are offline.'**
  String get alwaysReadySubtitle;

  /// No description provided for @privateByDesign.
  ///
  /// In en, this message translates to:
  /// **'Private by design'**
  String get privateByDesign;

  /// No description provided for @privateByDesignDesc.
  ///
  /// In en, this message translates to:
  /// **'Your account keys stay encrypted on this device. No account or cloud required.'**
  String get privateByDesignDesc;

  /// No description provided for @worksOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get worksOffline;

  /// No description provided for @worksOfflineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Code generation never depends on a server.'**
  String get worksOfflineSubtitle;

  /// No description provided for @deviceProtected.
  ///
  /// In en, this message translates to:
  /// **'Device protected'**
  String get deviceProtected;

  /// No description provided for @deviceProtectedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use screen privacy and device authentication.'**
  String get deviceProtectedSubtitle;

  /// No description provided for @makeItYours.
  ///
  /// In en, this message translates to:
  /// **'Make it yours'**
  String get makeItYours;

  /// No description provided for @makeItYoursDesc.
  ///
  /// In en, this message translates to:
  /// **'A few preferences to make Authora feel like yours.'**
  String get makeItYoursDesc;

  /// No description provided for @setProtection.
  ///
  /// In en, this message translates to:
  /// **'Protect your accounts'**
  String get setProtection;

  /// No description provided for @setProtectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Protect app access with your screen lock, biometrics, or an app PIN.'**
  String get setProtectionDesc;

  /// No description provided for @requireDeviceAuthOnboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your screen lock or biometrics, or your app PIN, to open Authora'**
  String get requireDeviceAuthOnboardingSubtitle;

  /// No description provided for @authoraLocked.
  ///
  /// In en, this message translates to:
  /// **'Authora is locked'**
  String get authoraLocked;

  /// No description provided for @verifyIdentity.
  ///
  /// In en, this message translates to:
  /// **'Verify your identity to view your codes.'**
  String get verifyIdentity;

  /// No description provided for @authenticating.
  ///
  /// In en, this message translates to:
  /// **'Authenticating…'**
  String get authenticating;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @authNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Authentication was not completed.'**
  String get authNotCompleted;

  /// No description provided for @couldNotLoadSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security settings could not be loaded.'**
  String get couldNotLoadSecurity;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Authora to view your verification codes'**
  String get unlockReason;

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trashTitle;

  /// No description provided for @trashUpdated.
  ///
  /// In en, this message translates to:
  /// **'Trash updated.'**
  String get trashUpdated;

  /// No description provided for @couldNotUpdateTrash.
  ///
  /// In en, this message translates to:
  /// **'Could not update Trash.'**
  String get couldNotUpdateTrash;

  /// No description provided for @couldNotLoadTrash.
  ///
  /// In en, this message translates to:
  /// **'Could not load Trash.'**
  String get couldNotLoadTrash;

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// No description provided for @deletePermanentlyTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently?'**
  String get deletePermanentlyTitle;

  /// Permanent delete confirmation
  ///
  /// In en, this message translates to:
  /// **'{issuer} ({label}) and its secret cannot be recovered.'**
  String deletePermanentlyBody(String issuer, String label);

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmpty;

  /// No description provided for @trashEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Deleted accounts will appear here until you remove them permanently.'**
  String get trashEmptyBody;

  /// No description provided for @noQrInImage.
  ///
  /// In en, this message translates to:
  /// **'No QR code found in that image.'**
  String get noQrInImage;

  /// No description provided for @couldNotOpenPhotos.
  ///
  /// In en, this message translates to:
  /// **'Could not open your photos.'**
  String get couldNotOpenPhotos;

  /// No description provided for @weakKeyTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak key'**
  String get weakKeyTitle;

  /// Weak key confirmation prompt
  ///
  /// In en, this message translates to:
  /// **'{message}\n\nImport it anyway?'**
  String importAnyway(String message);

  /// No description provided for @importWeakKey.
  ///
  /// In en, this message translates to:
  /// **'Import weak key'**
  String get importWeakKey;

  /// No description provided for @addAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Add an account'**
  String get addAnAccount;

  /// No description provided for @secretStaysEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Your secret stays encrypted on this device'**
  String get secretStaysEncrypted;

  /// No description provided for @closeAction.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQr;

  /// No description provided for @setupKey.
  ///
  /// In en, this message translates to:
  /// **'Setup key'**
  String get setupKey;

  /// No description provided for @saveAccount.
  ///
  /// In en, this message translates to:
  /// **'Save account'**
  String get saveAccount;

  /// No description provided for @editAccount.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get editAccount;

  /// No description provided for @qrCodeAction.
  ///
  /// In en, this message translates to:
  /// **'Show QR code'**
  String get qrCodeAction;

  /// No description provided for @addTagAction.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTagAction;

  /// No description provided for @tagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsLabel;

  /// No description provided for @addNewTag.
  ///
  /// In en, this message translates to:
  /// **'Add new'**
  String get addNewTag;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagName;

  /// No description provided for @tagSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save tags. Please try again.'**
  String get tagSaveFailed;

  /// No description provided for @tagsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load tags. Tap to retry.'**
  String get tagsLoadFailed;

  /// No description provided for @allTags.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allTags;

  /// No description provided for @accountLayout.
  ///
  /// In en, this message translates to:
  /// **'Account layout'**
  String get accountLayout;

  /// No description provided for @showGridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get showGridView;

  /// No description provided for @showListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get showListView;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get closeSearch;

  /// No description provided for @noMatchingAccounts.
  ///
  /// In en, this message translates to:
  /// **'No matching accounts'**
  String get noMatchingAccounts;

  /// No description provided for @tagsHint.
  ///
  /// In en, this message translates to:
  /// **'Work, Personal (separate with commas)'**
  String get tagsHint;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @qrCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'This QR code contains your setup key. Scan it to add this account on another device.'**
  String get qrCodeDescription;

  /// No description provided for @qrAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to show the setup QR code.'**
  String get qrAuthRequired;

  /// No description provided for @accountDetailsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open this account.'**
  String get accountDetailsFailed;

  /// No description provided for @reviewService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get reviewService;

  /// No description provided for @reviewAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get reviewAccount;

  /// No description provided for @reviewType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get reviewType;

  /// No description provided for @reviewAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get reviewAlgorithm;

  /// No description provided for @reviewDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get reviewDigits;

  /// No description provided for @reviewPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get reviewPeriod;

  /// No description provided for @reviewCounter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get reviewCounter;

  /// No description provided for @standardLabel.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standardLabel;

  /// No description provided for @readyToImport.
  ///
  /// In en, this message translates to:
  /// **'Ready to import.'**
  String get readyToImport;

  /// No description provided for @legacyFormat.
  ///
  /// In en, this message translates to:
  /// **'Legacy format'**
  String get legacyFormat;

  /// No description provided for @keptForCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Kept for compatibility.'**
  String get keptForCompatibility;

  /// No description provided for @weakSecret.
  ///
  /// In en, this message translates to:
  /// **'Weak secret'**
  String get weakSecret;

  /// No description provided for @weakRecommended.
  ///
  /// In en, this message translates to:
  /// **'This key is weaker than recommended.'**
  String get weakRecommended;

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importAction;

  /// No description provided for @readingCode.
  ///
  /// In en, this message translates to:
  /// **'Reading code…'**
  String get readingCode;

  /// No description provided for @placeQrInside.
  ///
  /// In en, this message translates to:
  /// **'Place the QR code inside the frame'**
  String get placeQrInside;

  /// No description provided for @scanningOnlyDevice.
  ///
  /// In en, this message translates to:
  /// **'Scanning happens only on your device'**
  String get scanningOnlyDevice;

  /// No description provided for @scanQrCode.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get scanQrCode;

  /// No description provided for @scanQrCodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use your camera to scan a setup code'**
  String get scanQrCodeSubtitle;

  /// No description provided for @addFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Add from gallery'**
  String get addFromGallery;

  /// No description provided for @addFromGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a QR code image from your phone'**
  String get addFromGallerySubtitle;

  /// No description provided for @enterSetupKey.
  ///
  /// In en, this message translates to:
  /// **'Enter setup key'**
  String get enterSetupKey;

  /// No description provided for @enterSetupKeySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Type the service details and secret manually'**
  String get enterSetupKeySubtitle;

  /// No description provided for @accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountType;

  /// No description provided for @totpLabel.
  ///
  /// In en, this message translates to:
  /// **'Time-based (TOTP)'**
  String get totpLabel;

  /// No description provided for @hotpLabel.
  ///
  /// In en, this message translates to:
  /// **'Counter-based (HOTP)'**
  String get hotpLabel;

  /// No description provided for @steamLabel.
  ///
  /// In en, this message translates to:
  /// **'Steam Guard'**
  String get steamLabel;

  /// No description provided for @enterServiceName.
  ///
  /// In en, this message translates to:
  /// **'Enter the service name'**
  String get enterServiceName;

  /// No description provided for @serviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get serviceLabel;

  /// No description provided for @serviceHint.
  ///
  /// In en, this message translates to:
  /// **'GitHub, Dropbox, Microsoft…'**
  String get serviceHint;

  /// No description provided for @enterAccountName.
  ///
  /// In en, this message translates to:
  /// **'Enter the account name'**
  String get enterAccountName;

  /// No description provided for @accountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountNameLabel;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'name@example.com'**
  String get accountNameHint;

  /// No description provided for @enterSetupKeyValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter the setup key'**
  String get enterSetupKeyValidation;

  /// No description provided for @sharedSecret.
  ///
  /// In en, this message translates to:
  /// **'Shared secret'**
  String get sharedSecret;

  /// No description provided for @setupKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'Setup key'**
  String get setupKeyLabel;

  /// No description provided for @steamHint.
  ///
  /// In en, this message translates to:
  /// **'Steam shared secret'**
  String get steamHint;

  /// No description provided for @base32Hint.
  ///
  /// In en, this message translates to:
  /// **'8 or more Base32 characters'**
  String get base32Hint;

  /// No description provided for @algorithmLabel.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get algorithmLabel;

  /// No description provided for @digitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Digits'**
  String get digitsLabel;

  /// No description provided for @periodSeconds.
  ///
  /// In en, this message translates to:
  /// **'Period (seconds)'**
  String get periodSeconds;

  /// No description provided for @periodHint.
  ///
  /// In en, this message translates to:
  /// **'30'**
  String get periodHint;

  /// No description provided for @initialCounter.
  ///
  /// In en, this message translates to:
  /// **'Initial counter'**
  String get initialCounter;

  /// No description provided for @counterHint.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get counterHint;

  /// No description provided for @steamNotice.
  ///
  /// In en, this message translates to:
  /// **'Steam Guard offline login codes only. Trade and market confirmations are not supported.'**
  String get steamNotice;

  /// No description provided for @showSetupKey.
  ///
  /// In en, this message translates to:
  /// **'Show setup key'**
  String get showSetupKey;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @hideSetupKey.
  ///
  /// In en, this message translates to:
  /// **'Hide setup key'**
  String get hideSetupKey;

  /// No description provided for @protectionShowCodes.
  ///
  /// In en, this message translates to:
  /// **'Show codes'**
  String get protectionShowCodes;

  /// No description provided for @protectionEnablePreview.
  ///
  /// In en, this message translates to:
  /// **'Enable preview'**
  String get protectionEnablePreview;

  /// No description provided for @protectionDisable.
  ///
  /// In en, this message translates to:
  /// **'Disable'**
  String get protectionDisable;

  /// No description provided for @disableDeviceAuthTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off app lock?'**
  String get disableDeviceAuthTitle;

  /// No description provided for @disableScreenPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Disable screen privacy?'**
  String get disableScreenPrivacyTitle;

  /// No description provided for @showCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Show verification codes?'**
  String get showCodesTitle;

  /// No description provided for @showNextCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Show the next code?'**
  String get showNextCodeTitle;

  /// No description provided for @disableDeviceAuthBody.
  ///
  /// In en, this message translates to:
  /// **'Anyone with access to your unlocked device could open Authora without verifying their identity.'**
  String get disableDeviceAuthBody;

  /// No description provided for @disableScreenPrivacyIos.
  ///
  /// In en, this message translates to:
  /// **'Your verification codes and account details may become visible in app-switcher previews.'**
  String get disableScreenPrivacyIos;

  /// No description provided for @disableScreenPrivacyAndroid.
  ///
  /// In en, this message translates to:
  /// **'Your verification codes and account details may become visible in screenshots, screen recordings and app-switcher previews.'**
  String get disableScreenPrivacyAndroid;

  /// No description provided for @showCodesBody.
  ///
  /// In en, this message translates to:
  /// **'Your current verification codes will be visible instead of masked. Someone looking at your screen could read and use a code before it expires.'**
  String get showCodesBody;

  /// No description provided for @showNextBody.
  ///
  /// In en, this message translates to:
  /// **'Authora will preview the upcoming verification code before it becomes active. Someone looking at your screen could read it and use it when its turn begins.'**
  String get showNextBody;

  /// No description provided for @needVerifyIdentity.
  ///
  /// In en, this message translates to:
  /// **'You will need to verify your identity to continue.'**
  String get needVerifyIdentity;

  /// No description provided for @keepProtection.
  ///
  /// In en, this message translates to:
  /// **'Keep protection'**
  String get keepProtection;

  /// No description provided for @msgCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get msgCodeCopied;

  /// No description provided for @msgSetupPinFirst.
  ///
  /// In en, this message translates to:
  /// **'Set up a device PIN, fingerprint, or Face ID first.'**
  String get msgSetupPinFirst;

  /// No description provided for @msgAuthEnableLock.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to enable app lock.'**
  String get msgAuthEnableLock;

  /// No description provided for @msgAuthDisableLock.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to disable app lock.'**
  String get msgAuthDisableLock;

  /// No description provided for @msgAppLockEnabled.
  ///
  /// In en, this message translates to:
  /// **'App lock enabled'**
  String get msgAppLockEnabled;

  /// No description provided for @msgAppLockDisabled.
  ///
  /// In en, this message translates to:
  /// **'App lock disabled'**
  String get msgAppLockDisabled;

  /// No description provided for @msgAuthDisablePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to disable screen privacy.'**
  String get msgAuthDisablePrivacy;

  /// No description provided for @msgPrivacyEnabled.
  ///
  /// In en, this message translates to:
  /// **'Screen privacy enabled'**
  String get msgPrivacyEnabled;

  /// No description provided for @msgPrivacyDisabled.
  ///
  /// In en, this message translates to:
  /// **'Screen privacy disabled'**
  String get msgPrivacyDisabled;

  /// No description provided for @msgAuthShowCodes.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to show verification codes.'**
  String get msgAuthShowCodes;

  /// No description provided for @msgCodesHidden.
  ///
  /// In en, this message translates to:
  /// **'Verification codes hidden'**
  String get msgCodesHidden;

  /// No description provided for @msgCodesVisible.
  ///
  /// In en, this message translates to:
  /// **'Verification codes visible'**
  String get msgCodesVisible;

  /// No description provided for @msgAuthShowNext.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to show the next code.'**
  String get msgAuthShowNext;

  /// No description provided for @msgNextEnabled.
  ///
  /// In en, this message translates to:
  /// **'Next code preview enabled'**
  String get msgNextEnabled;

  /// No description provided for @msgNextDisabled.
  ///
  /// In en, this message translates to:
  /// **'Next code preview disabled'**
  String get msgNextDisabled;

  /// No description provided for @msgOnboardingComplete.
  ///
  /// In en, this message translates to:
  /// **'Onboarding complete'**
  String get msgOnboardingComplete;

  /// No description provided for @msgSecurityUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Security settings could not be updated.'**
  String get msgSecurityUpdateFailed;

  /// HOTP code generated confirmation
  ///
  /// In en, this message translates to:
  /// **'Code generated for counter {counter}.'**
  String codeGenerated(int counter);

  /// No description provided for @manageTags.
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get manageTags;

  /// No description provided for @manageTagsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create, rename and remove tags'**
  String get manageTagsSubtitle;

  /// No description provided for @renameTag.
  ///
  /// In en, this message translates to:
  /// **'Rename tag'**
  String get renameTag;

  /// No description provided for @deleteTagTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove tag?'**
  String get deleteTagTitle;

  /// No description provided for @deleteTagBody.
  ///
  /// In en, this message translates to:
  /// **'This tag will be removed from all accounts. Your accounts will stay in your vault.'**
  String get deleteTagBody;

  /// No description provided for @noTagsYet.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get noTagsYet;

  /// No description provided for @noTagsBody.
  ///
  /// In en, this message translates to:
  /// **'Create tags to organize your accounts.'**
  String get noTagsBody;

  /// No description provided for @accountIcon.
  ///
  /// In en, this message translates to:
  /// **'Account icon'**
  String get accountIcon;

  /// No description provided for @changeIcon.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get changeIcon;

  /// No description provided for @searchIcons.
  ///
  /// In en, this message translates to:
  /// **'Search icons'**
  String get searchIcons;

  /// No description provided for @automaticIcon.
  ///
  /// In en, this message translates to:
  /// **'Automatic icon'**
  String get automaticIcon;

  /// No description provided for @noIconsFound.
  ///
  /// In en, this message translates to:
  /// **'No icons found'**
  String get noIconsFound;

  /// No description provided for @accountInTrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Already in Trash'**
  String get accountInTrashTitle;

  /// No description provided for @accountInTrashBody.
  ///
  /// In en, this message translates to:
  /// **'{issuer} is in your Trash. Restore it to use it again.'**
  String accountInTrashBody(String issuer);

  /// No description provided for @accountAlreadyAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get accountAlreadyAddedTitle;

  /// No description provided for @accountAlreadyAddedBody.
  ///
  /// In en, this message translates to:
  /// **'This account is already in your list.'**
  String get accountAlreadyAddedBody;

  /// No description provided for @restoreFromTrashAction.
  ///
  /// In en, this message translates to:
  /// **'Restore from Trash'**
  String get restoreFromTrashAction;

  /// No description provided for @moveToTrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Move to trash?'**
  String get moveToTrashTitle;

  /// No description provided for @moveToTrashBody.
  ///
  /// In en, this message translates to:
  /// **'Move {issuer} to trash? You can restore it later.'**
  String moveToTrashBody(String issuer);

  /// No description provided for @moveToTrashAction.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get moveToTrashAction;

  /// No description provided for @brandIconsCredit.
  ///
  /// In en, this message translates to:
  /// **'Brand icons'**
  String get brandIconsCredit;

  /// No description provided for @vaultPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your vault password'**
  String get vaultPasswordTitle;

  /// No description provided for @vaultPasswordRules.
  ///
  /// In en, this message translates to:
  /// **'Use 8–64 characters with an uppercase letter, a lowercase letter, a number, and a special character.'**
  String get vaultPasswordRules;

  /// No description provided for @vaultPasswordSetupHint.
  ///
  /// In en, this message translates to:
  /// **'This password protects all your account keys and encrypted exports. Keep it safe: it cannot be recovered. On devices without an app PIN, screen lock, or biometrics, you must enter it each time you open Authora.'**
  String get vaultPasswordSetupHint;

  /// No description provided for @vaultPasswordUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the vault password you created during setup.'**
  String get vaultPasswordUnlockHint;

  /// No description provided for @vaultPasswordOnboardingHint.
  ///
  /// In en, this message translates to:
  /// **'Create a vault password when you finish setup. It protects every account key and your .authora exports.'**
  String get vaultPasswordOnboardingHint;

  /// No description provided for @vaultPasswordUnlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your vault password to unlock your account keys.'**
  String get vaultPasswordUnlockSubtitle;

  /// No description provided for @deviceLockRemovedNotice.
  ///
  /// In en, this message translates to:
  /// **'This phone no longer has a screen lock. Use your vault password, then set a screen lock or an app PIN.'**
  String get deviceLockRemovedNotice;

  /// No description provided for @confirmVaultPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm vault password'**
  String get confirmVaultPasswordTitle;

  /// No description provided for @confirmAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordMismatch;

  /// No description provided for @createPasswordAction.
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get createPasswordAction;

  /// No description provided for @decryptAction.
  ///
  /// In en, this message translates to:
  /// **'Decrypt'**
  String get decryptAction;

  /// No description provided for @protectExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your export'**
  String get protectExportTitle;

  /// No description provided for @encryptExportAction.
  ///
  /// In en, this message translates to:
  /// **'Encrypt and export'**
  String get encryptExportAction;

  /// No description provided for @exportPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Keep this password: it is required to import this file on another device.'**
  String get exportPasswordHint;

  /// No description provided for @importPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the password used to encrypt this export.'**
  String get importPasswordHint;

  /// No description provided for @encryptedTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted .authora'**
  String get encryptedTransferTitle;

  /// No description provided for @encryptedTransferHint.
  ///
  /// In en, this message translates to:
  /// **'Uses your vault password; enter it to import on another device'**
  String get encryptedTransferHint;

  /// No description provided for @decryptTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Decrypt .authora file'**
  String get decryptTransferTitle;

  /// No description provided for @passwordChecklistLength.
  ///
  /// In en, this message translates to:
  /// **'8–64 characters'**
  String get passwordChecklistLength;

  /// No description provided for @passwordChecklistUppercase.
  ///
  /// In en, this message translates to:
  /// **'An uppercase letter (A–Z)'**
  String get passwordChecklistUppercase;

  /// No description provided for @passwordChecklistLowercase.
  ///
  /// In en, this message translates to:
  /// **'A lowercase letter (a–z)'**
  String get passwordChecklistLowercase;

  /// No description provided for @passwordChecklistNumber.
  ///
  /// In en, this message translates to:
  /// **'A number (0–9)'**
  String get passwordChecklistNumber;

  /// No description provided for @passwordChecklistSpecial.
  ///
  /// In en, this message translates to:
  /// **'A special character (e.g. !@#)'**
  String get passwordChecklistSpecial;

  /// No description provided for @passwordChecklistMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords match'**
  String get passwordChecklistMatch;

  /// No description provided for @passwordRequirementsNotMet.
  ///
  /// In en, this message translates to:
  /// **'Meet all password requirements.'**
  String get passwordRequirementsNotMet;

  /// No description provided for @vaultPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Password does not match. Try your vault password again.'**
  String get vaultPasswordIncorrect;

  /// No description provided for @biometricVaultUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock vault with screen lock or biometrics'**
  String get biometricVaultUnlockTitle;

  /// No description provided for @biometricVaultUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'Use screen lock or biometrics instead of entering your vault password.'**
  String get biometricVaultUnlockHint;

  /// No description provided for @biometricVaultUnlockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock or biometrics first.'**
  String get biometricVaultUnlockUnavailable;

  /// No description provided for @pinCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your app PIN'**
  String get pinCreateTitle;

  /// No description provided for @pinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your PIN'**
  String get pinConfirmTitle;

  /// No description provided for @pinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your app PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinSetupHint.
  ///
  /// In en, this message translates to:
  /// **'Choose six digits to protect app access and sensitive settings.'**
  String get pinSetupHint;

  /// No description provided for @pinUnlockHint.
  ///
  /// In en, this message translates to:
  /// **'Use your Authora PIN to verify your identity.'**
  String get pinUnlockHint;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match. Try again.'**
  String get pinMismatch;

  /// No description provided for @pinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN. Try again.'**
  String get pinIncorrect;

  /// No description provided for @pinUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not verify or save the PIN. Please try again.'**
  String get pinUnavailable;

  /// No description provided for @pinRetryAfter.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {seconds}s.'**
  String pinRetryAfter(int seconds);

  /// No description provided for @pinRetryAfterMinutes.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {minutes}m {seconds}s.'**
  String pinRetryAfterMinutes(int minutes, int seconds);

  /// No description provided for @pinDigitsEntered.
  ///
  /// In en, this message translates to:
  /// **'{count} of 6 PIN digits entered'**
  String pinDigitsEntered(int count);

  /// No description provided for @pinDeleteDigit.
  ///
  /// In en, this message translates to:
  /// **'Delete last digit'**
  String get pinDeleteDigit;

  /// No description provided for @pinSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set app PIN'**
  String get pinSetTitle;

  /// No description provided for @pinChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change app PIN'**
  String get pinChangeTitle;

  /// No description provided for @pinSettingHint.
  ///
  /// In en, this message translates to:
  /// **'Unlock with a PIN, or use it as a fallback for your screen lock or biometrics.'**
  String get pinSettingHint;

  /// No description provided for @pinRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove app PIN'**
  String get pinRemoveTitle;

  /// No description provided for @pinRemoveHint.
  ///
  /// In en, this message translates to:
  /// **'Remove the PIN. App lock stays on if a screen lock or biometrics are enabled.'**
  String get pinRemoveHint;

  /// No description provided for @appAuthenticationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock or biometrics, or set an app PIN, first.'**
  String get appAuthenticationUnavailable;

  /// No description provided for @deviceAuthPasswordNotice.
  ///
  /// In en, this message translates to:
  /// **'Without a screen lock or app PIN, Authora asks for your vault password every time it needs to verify you or unlock.'**
  String get deviceAuthPasswordNotice;

  /// No description provided for @useBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Use screen lock or biometrics'**
  String get useBiometrics;

  /// No description provided for @useBiometricsHint.
  ///
  /// In en, this message translates to:
  /// **'Try your screen lock or biometrics first; keep your PIN as a fallback.'**
  String get useBiometricsHint;

  /// No description provided for @biometricSwitchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch. Set up a screen lock or biometrics in device settings and complete both checks.'**
  String get biometricSwitchFailed;

  /// No description provided for @decryptingVault.
  ///
  /// In en, this message translates to:
  /// **'Decrypting your vault…'**
  String get decryptingVault;

  /// No description provided for @securingVault.
  ///
  /// In en, this message translates to:
  /// **'Securing your vault…'**
  String get securingVault;

  /// No description provided for @securingVaultHint.
  ///
  /// In en, this message translates to:
  /// **'Creating your password protection. This may take a few seconds.'**
  String get securingVaultHint;

  /// No description provided for @decryptingVaultHint.
  ///
  /// In en, this message translates to:
  /// **'Preparing your accounts securely.'**
  String get decryptingVaultHint;

  /// No description provided for @onlineServiceIcons.
  ///
  /// In en, this message translates to:
  /// **'Online service icons'**
  String get onlineServiceIcons;

  /// No description provided for @onlineServiceIconsDescription.
  ///
  /// In en, this message translates to:
  /// **'Download logos from thesvg.org. This shares service names and your IP address. Off uses initials.'**
  String get onlineServiceIconsDescription;

  /// No description provided for @usePin.
  ///
  /// In en, this message translates to:
  /// **'Use PIN'**
  String get usePin;

  /// No description provided for @useVaultPassword.
  ///
  /// In en, this message translates to:
  /// **'Use vault password'**
  String get useVaultPassword;

  /// No description provided for @transferText.
  ///
  /// In en, this message translates to:
  /// **'Plain text (.txt)'**
  String get transferText;

  /// No description provided for @transferTextHint.
  ///
  /// In en, this message translates to:
  /// **'One otpauth URI per line, with account tags and notes'**
  String get transferTextHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noMatchingAccountsHint.
  ///
  /// In en, this message translates to:
  /// **'Try another name or clear your search and tags.'**
  String get noMatchingAccountsHint;

  /// No description provided for @accountsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load accounts'**
  String get accountsLoadFailed;

  /// No description provided for @accountsLoadFailedHint.
  ///
  /// In en, this message translates to:
  /// **'Try again to open your vault.'**
  String get accountsLoadFailedHint;

  /// No description provided for @codeExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Refreshes in {seconds} seconds'**
  String codeExpiresIn(int seconds);

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String secondsShort(int seconds);

  /// No description provided for @scanQrHint.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code shown by your service.'**
  String get scanQrHint;

  /// No description provided for @galleryQrHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved QR code or screenshot.'**
  String get galleryQrHint;

  /// No description provided for @manualKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Type or paste a setup key.'**
  String get manualKeyHint;

  /// No description provided for @securitySection.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securitySection;

  /// No description provided for @biometricsTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen lock or biometrics'**
  String get biometricsTitle;

  /// No description provided for @biometricsSettingHint.
  ///
  /// In en, this message translates to:
  /// **'Use your screen lock, fingerprint, or face to unlock Authora.'**
  String get biometricsSettingHint;

  /// No description provided for @appPinTitle.
  ///
  /// In en, this message translates to:
  /// **'App PIN'**
  String get appPinTitle;

  /// No description provided for @pinManageHint.
  ///
  /// In en, this message translates to:
  /// **'Change or remove your app PIN.'**
  String get pinManageHint;

  /// No description provided for @privacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacySection;

  /// No description provided for @codesDisplaySection.
  ///
  /// In en, this message translates to:
  /// **'Codes & display'**
  String get codesDisplaySection;

  /// No description provided for @recommendedBackup.
  ///
  /// In en, this message translates to:
  /// **'Recommended for backups'**
  String get recommendedBackup;

  /// No description provided for @otherExportFormats.
  ///
  /// In en, this message translates to:
  /// **'Other export formats'**
  String get otherExportFormats;

  /// No description provided for @readableExportHint.
  ///
  /// In en, this message translates to:
  /// **'These files are readable without a password. Keep them private.'**
  String get readableExportHint;

  /// No description provided for @removePinWithoutDeviceLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove app PIN?'**
  String get removePinWithoutDeviceLockTitle;

  /// No description provided for @removePinWithoutDeviceLockMessage.
  ///
  /// In en, this message translates to:
  /// **'This device has no screen lock. Without the app PIN, you will need your vault password every time you open Authora. The encrypted database stays protected.'**
  String get removePinWithoutDeviceLockMessage;

  /// No description provided for @removePinSwitchToScreenLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove app PIN?'**
  String get removePinSwitchToScreenLockTitle;

  /// No description provided for @removePinSwitchToScreenLockMessage.
  ///
  /// In en, this message translates to:
  /// **'App lock stays on. After you remove the PIN, unlock Authora with your phone\'s screen lock or biometrics.'**
  String get removePinSwitchToScreenLockMessage;

  /// No description provided for @appLockExplanation.
  ///
  /// In en, this message translates to:
  /// **'App lock is on when your screen lock or biometrics, or an app PIN, is enabled.'**
  String get appLockExplanation;

  /// No description provided for @vaultMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved accounts not found'**
  String get vaultMissingTitle;

  /// No description provided for @vaultMissingExplanation.
  ///
  /// In en, this message translates to:
  /// **'The encrypted database for this install is missing, so saved accounts cannot be opened here. Set up Authora again, then restore your accounts from a .authora backup.'**
  String get vaultMissingExplanation;

  /// No description provided for @vaultMissingError.
  ///
  /// In en, this message translates to:
  /// **'Your saved accounts are unavailable on this install.'**
  String get vaultMissingError;

  /// No description provided for @vaultResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset Authora'**
  String get vaultResetAction;

  /// No description provided for @vaultResetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Authora?'**
  String get vaultResetConfirmTitle;

  /// No description provided for @vaultResetConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your saved accounts are gone from this install because the encrypted database does not exist. This only clears the leftover security settings so Authora can be set up again. You can restore your accounts from a .authora backup afterwards.'**
  String get vaultResetConfirmMessage;

  /// No description provided for @vaultResetConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Reset and set up again'**
  String get vaultResetConfirmAction;

  /// No description provided for @accountMenuManageSection.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get accountMenuManageSection;

  /// No description provided for @accountMenuShareSection.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get accountMenuShareSection;

  /// No description provided for @accountMenuDangerSection.
  ///
  /// In en, this message translates to:
  /// **'Danger'**
  String get accountMenuDangerSection;

  /// No description provided for @transferExportSection.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get transferExportSection;

  /// No description provided for @transferImportSection.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get transferImportSection;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
