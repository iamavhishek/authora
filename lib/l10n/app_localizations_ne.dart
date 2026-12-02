// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get copyWhenHidden => 'लुकाइएको बेला कपी गर्नुहोस्';

  @override
  String get copyWhenHiddenSubtitle =>
      'लुकाइएका कोड कपी गर्न अनुमति दिनुहोस्। सक्षम गर्न प्रमाणीकरण आवश्यक छ।';

  @override
  String get msgAuthCopyWhenHidden =>
      'लुकाइएका कोड कपी गर्न सक्षम बनाउन प्रमाणीकरण गर्नुहोस्।';

  @override
  String get transferTitle => 'निर्यात र आयात';

  @override
  String get transferSubtitle => 'खाताहरूको ब्याकअप वा Authora मा आयात';

  @override
  String get transferWarning =>
      'JSON, SQL, पाठ र HTML निर्यात इन्क्रिप्ट हुँदैनन्। पासवर्डले सुरक्षित ब्याकअपको लागि .authora छान्नुहोस्। पढ्न मिल्ने निर्यात पाउनेले तपाईंको कोड बनाउन सक्छ। निजी राख्नुहोस्। सुरक्षित PIN र रद्दीटोकरीका खाताहरू निर्यात हुँदैनन्।';

  @override
  String get transferExport => 'खाताहरू निर्यात';

  @override
  String get transferJson => 'JSON ब्याकअप';

  @override
  String get transferJsonHint => 'खाता, ट्याग, नोट र कोड सेटिङ पुनर्स्थापना';

  @override
  String get transferSql => 'SQL ब्याकअप';

  @override
  String get transferSqlHint =>
      'नाम, खाता र पुनर्स्थापना डाटासहित Authora तालिका';

  @override
  String get transferHtml => 'HTML कागजात';

  @override
  String get transferHtmlHint =>
      'नाम, खाता र QR कोड छाप्न मिल्ने · निर्यात मात्र';

  @override
  String get transferImport => 'खाताहरू आयात';

  @override
  String get transferImportHint =>
      '.authora, Authora JSON वा SQL ब्याकअप आयात गर्नुहोस्। पुराना खाताहरू सुरक्षित रहन्छन्; रद्दीटोकरीसहित दोहोरिएका कुञ्जीहरू छोडिन्छन्।';

  @override
  String get transferChooseFile => 'ब्याकअप फाइल छान्नुहोस्';

  @override
  String get transferDemo => 'आयात नमुना';

  @override
  String get transferDemoHint =>
      'हाम्रो संरचना डाउनलोड गरी नमुना डाटा बदल्नुहोस्। नमुना कुञ्जी सार्वजनिक छन्; वास्तविक खातामा प्रयोग नगर्नुहोस्।';

  @override
  String get transferDemoJson => 'नमुना JSON';

  @override
  String get transferDemoSql => 'नमुना SQL';

  @override
  String get transferReview => 'आयात समीक्षा';

  @override
  String get transferReviewHint =>
      'यी खाता र ट्याग थप्न पुष्टि गर्नुहोस्। कुनै खाता बदलिँदैन। SQL आदेश चलाइँदैन।';

  @override
  String get transferConfirm => 'आयात पुष्टि';

  @override
  String get transferCancel => 'रद्द';

  @override
  String get transferSave => 'प्रमाणीकरण गरी सुरक्षित गर्नुहोस्';

  @override
  String get transferBusy => 'सुरक्षित रूपमा काम हुँदैछ…';

  @override
  String get transferEmpty =>
      'यो फाइलमा खाता छैन। यसको ट्याग सूची आयात गर्न सकिन्छ।';

  @override
  String get transferSaved => 'निर्यात सुरक्षित भयो। यो फाइल गोप्य राख्नुहोस्।';

  @override
  String get transferDemoSaved =>
      'नमुना सुरक्षित भयो। आयातअघि नमुना डाटा बदल्नुहोस्।';

  @override
  String get transferAuthRequired =>
      'प्रमाणीकरण आवश्यक छ। फेरि प्रयास गर्नुहोस्।';

  @override
  String get transferInvalid =>
      'मान्य Authora JSON वा SQL निर्यात (संस्करण १) प्रयोग गर्नुहोस्।';

  @override
  String get transferTooLarge => 'आयात फाइल ५ MB भन्दा सानो हुनुपर्छ।';

  @override
  String get transferNoAccounts => 'निर्यात गर्न खाता छैन।';

  @override
  String get transferTooManyAccounts =>
      'ब्याकअपमा बढीमा १,००० खाता राख्न सकिन्छ।';

  @override
  String get transferAccountIdTooLong =>
      'निर्यात गर्न खाताको आईडी धेरै लामो छ।';

  @override
  String get transferExportTooLarge =>
      'ब्याकअप धेरै ठूलो छ। यसलाई ५ MB भन्दा कम राख्नुहोस्।';

  @override
  String transferNotesTooLong(String issuer, String label) {
    return '$issuer ($label) का नोटहरू धेरै लामो छन्। नोटहरू बढीमा १०,००० अक्षरका हुन सक्छन्।';
  }

  @override
  String get notesTooLong => 'नोटहरू बढीमा १०,००० अक्षरका हुन सक्छन्।';

  @override
  String get transferFailed =>
      'स्थानान्तरण असफल भयो। फाइल अनुमति जाँच्नुहोस्, Authora अनलक गरी फेरि प्रयास गर्नुहोस्।';

  @override
  String transferImported(int added, int skipped) {
    return '$added खाता आयात भयो। $skipped दोहोरिएका खाता छोडियो।';
  }

  @override
  String get appTitle => 'Authora';

  @override
  String get settingsTitle => 'सेटिङ';

  @override
  String get appearanceSection => 'रूप र रङ';

  @override
  String get appTheme => 'थिम';

  @override
  String get appThemeSubtitle => 'एप कस्तो देखियोस् छान्नुहोस्';

  @override
  String get themeSystem => 'फोन अनुसार';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'अँध्यारो';

  @override
  String get accentColor => 'मुख्य रङ';

  @override
  String get showAllColors => 'सबै देखाउने';

  @override
  String get accentDevice => 'फोनको रङ';

  @override
  String get accentEmerald => 'पन्ना हरियो';

  @override
  String get accentMint => 'पुदिना हरियो';

  @override
  String get accentCyan => 'आकाशी';

  @override
  String get accentOcean => 'समुद्री निलो';

  @override
  String get accentIndigo => 'गाढा निलो';

  @override
  String get accentViolet => 'बैजनी';

  @override
  String get accentPurple => 'जामुनी';

  @override
  String get accentMagenta => 'गाढा गुलाबी';

  @override
  String get accentSunset => 'सुन्तला';

  @override
  String get accentAmber => 'पहेँलो';

  @override
  String get accentRose => 'गुलाबी';

  @override
  String get accentCrimson => 'गाढा रातो';

  @override
  String get securityPrivacySection => 'सुरक्षा र गोपनीयता';

  @override
  String get requireDeviceAuth => 'एप लक';

  @override
  String get requireDeviceAuthSubtitle =>
      'Authora खोल्न स्क्रिन लक वा बायोमेट्रिक्स, वा एप पिन प्रयोग गर्नुहोस्';

  @override
  String get screenPrivacy => 'स्क्रिन गोप्य राख्ने';

  @override
  String get screenPrivacyUnavailable =>
      'यो फोनमा स्क्रिन गोप्य राख्ने सुविधा छैन';

  @override
  String get screenPrivacyIos => 'एप स्विचरमा Authora को स्क्रिन नदेखाउने';

  @override
  String get screenPrivacyAndroid =>
      'स्क्रिन नदेखाउने, स्क्रिनसट र रेकर्डिङ रोक्ने';

  @override
  String get hideCodes => 'कोड लुकाउने';

  @override
  String get hideCodesSubtitle => 'कोड ### ### देखाइन्छ';

  @override
  String get showNextCode => 'अर्को कोड देखाउने';

  @override
  String get showNextCodeSubtitle =>
      'अहिलेको कोडपछि आउने कोड पहिल्यै हेर्नुहोस्';

  @override
  String get dataSection => 'डाटा';

  @override
  String get trashSubtitle =>
      'मेटिएका खाता फिर्ता ल्याउनुहोस् वा सधैँका लागि हटाउनुहोस्';

  @override
  String get aboutSection => 'एपबारे';

  @override
  String get localEncryptedStorage => 'फोनमै सुरक्षित';

  @override
  String get localEncryptedStorageSubtitle =>
      'तपाईंका गोप्य कुञ्जी यो फोनबाट बाहिर जाँदैनन्';

  @override
  String versionNumber(String version) {
    return 'संस्करण $version';
  }

  @override
  String get languageSection => 'भाषा';

  @override
  String get appLanguage => 'एपको भाषा';

  @override
  String get appLanguageSubtitle => 'आफूलाई मन पर्ने भाषा छान्नुहोस्';

  @override
  String get languageSystem => 'फोनको भाषा';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get couldNotSaveSettings => 'सेटिङ सुरक्षित गर्न सकिएन।';

  @override
  String get settingsTooltip => 'सेटिङ';

  @override
  String get verificationCodes => 'भेरिफिकेसन कोड';

  @override
  String get tapToCopy => 'कपी गर्न कोडमा छुनुहोस्';

  @override
  String get tapToCopySubtitle =>
      'अर्को कोड कपी गर्न त्यसमा छुनुहोस्, हालको कोडका लागि अन्य ठाउँमा छुनुहोस्। सक्षम गर्न प्रमाणीकरण आवश्यक छ।';

  @override
  String get msgAuthTapToCopy =>
      'छोएर कपी गर्न सक्षम बनाउन प्रमाणीकरण गर्नुहोस्।';

  @override
  String get tapToCopySetting => 'छोएर कपी गर्ने';

  @override
  String get showAccountName => 'खाताको नाम देखाउने';

  @override
  String get showAccountNameSubtitle =>
      'प्रत्येक कोडमुनि प्रयोगकर्ता नाम वा इमेल देखाउनुहोस्। सक्षम गर्न प्रमाणीकरण आवश्यक छ।';

  @override
  String get msgAuthShowAccountNames =>
      'खाताका नामहरू देखाउन प्रमाणीकरण गर्नुहोस्।';

  @override
  String get sortAccounts => 'खाताको क्रम';

  @override
  String get sortNameAsc => 'नाम · A–Z';

  @override
  String get sortNameDesc => 'नाम · Z–A';

  @override
  String get sortNewest => 'थपिएको मिति · नयाँ पहिले';

  @override
  String get sortOldest => 'थपिएको मिति · पुरानो पहिले';

  @override
  String get accentForest => 'वन हरियो';

  @override
  String get accentOlive => 'जैतुन';

  @override
  String get accentLime => 'कागती हरियो';

  @override
  String get accentTurquoise => 'फिरोजा';

  @override
  String get accentSky => 'आकाशे';

  @override
  String get accentNavy => 'गाढा नीलो';

  @override
  String get accentLavender => 'ल्याभेन्डर';

  @override
  String get accentCoral => 'कोरल';

  @override
  String get accentCopper => 'तामा';

  @override
  String get accentSlate => 'स्लेट';

  @override
  String get searchAccounts => 'खाता खोज्नुहोस्';

  @override
  String get addAccount => 'खाता थप्नुहोस्';

  @override
  String get changesSaved => 'परिवर्तन सुरक्षित भयो।';

  @override
  String get couldNotUpdateAccount => 'खाता अपडेट गर्न सकिएन।';

  @override
  String get showCodesInSettings =>
      'कपी गर्न पहिले सेटिङमा गएर कोड देखिने बनाउनुहोस्।';

  @override
  String codeCopied(String issuer) {
    return '$issuer को कोड कपी भयो';
  }

  @override
  String get codeCopyFailed => 'कोड कपी गर्न सकिएन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get generateToReveal => 'कोड हेर्न नयाँ कोड बनाउनुहोस्';

  @override
  String counterLabel(int counter) {
    return 'काउन्टर $counter';
  }

  @override
  String get generateNextCode => 'अर्को कोड बनाउनुहोस्';

  @override
  String get forgetPin => 'PIN भुल्नुहोस्';

  @override
  String get removeSavedPin => 'राखिएको PIN हटाउनुहोस्';

  @override
  String get removeSavedPinTitle => 'राखिएको PIN हटाउने?';

  @override
  String get removeSavedPinBody => 'अब हरेक पटक एपले PIN सोध्नेछ।';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get remove => 'हटाउनुहोस्';

  @override
  String get enterPinToReveal => 'कोड हेर्न PIN राख्नुहोस्';

  @override
  String get enterPinRequired => 'PIN राख्नुहोस्';

  @override
  String get digitsOnly => 'अंक मात्र राख्नुहोस्';

  @override
  String get atLeast4Digits => 'कम्तीमा ४ अंक चाहिन्छ';

  @override
  String get atMost16Digits => 'बढीमा १६ अंक मात्र हुन्छ';

  @override
  String get pinHint => 'PIN';

  @override
  String get reveal => 'हेर्नुहोस्';

  @override
  String get savePinInVault => 'PIN लाई सुरक्षित भल्टमा राख्नुहोस्';

  @override
  String get enterPinFirst => 'पहिले PIN राख्नुहोस्।';

  @override
  String get savePinTitle => 'यो PIN राख्ने?';

  @override
  String get savePinBody =>
      'खुला भल्ट हातमा पर्ने जोसुकैले PIN नजानी कोड बनाउन सक्छ। PIN इन्क्रिप्टेड भल्टभित्र मात्र रहन्छ। राख्नुअघि फोनको लकबाट पहिचान प्रमाणित गर्नुपर्छ।';

  @override
  String get savePin => 'PIN राख्नुहोस्';

  @override
  String get resyncCounterAction => 'काउन्टर मिलाउनुहोस्…';

  @override
  String get resyncCounterTitle => 'काउन्टर मिलाउनुहोस्';

  @override
  String get enterNextCounter =>
      'सेवा प्रदायकले दिएको अर्को काउन्टरको संख्या राख्नुहोस्।';

  @override
  String currentCounterEnterHigher(int counter) {
    return 'अहिलेको काउन्टर: $counter। अगाडि बढ्न यसभन्दा ठूलो संख्या राख्नुहोस्।';
  }

  @override
  String get counterField => 'काउन्टर';

  @override
  String get allowBackward =>
      'पछाडि फर्कन दिने (जोखिम: पुरानो कोड फेरि चल्न सक्छ — फोनको लक चाहिन्छ)';

  @override
  String get save => 'सुरक्षित गर्नुहोस्';

  @override
  String get nextLabel => 'अर्को';

  @override
  String get moveToTrash => 'ट्र्यासमा पठाउनुहोस्';

  @override
  String get noAccountsYet => 'अहिले कुनै खाता छैन';

  @override
  String get noAccountsBody =>
      'QR कोड स्क्यान गर्नुहोस् वा सेटअप कुञ्जी राखेर\nबदलिइरहने भेरिफिकेसन कोड बनाउनुहोस्।';

  @override
  String get addFirstAccount => 'पहिलो खाता थप्नुहोस्';

  @override
  String get onboardingSaveFailed => 'सेटअप सुरक्षित गर्न सकिएन।';

  @override
  String get back => 'पछाडि';

  @override
  String get continueAction => 'अगाडि बढ्नुहोस्';

  @override
  String get finishSetup => 'सेटअप सक्नुहोस्';

  @override
  String pageOf(int current, int total) {
    return '$total मध्ये $current';
  }

  @override
  String get welcomeTitle => 'तपाईंका कोड, सजिलै र सफा';

  @override
  String get onboardingSampleAccount => 'नमुना खाता';

  @override
  String get onboardingSampleCode => 'नमुना कोड · साइन इनका लागि होइन';

  @override
  String get onboardingSettingsHint =>
      'यी विकल्पहरू सेटिङमा कुनै पनि बेला बदल्न सक्नुहुन्छ।';

  @override
  String get welcomeDesc => 'तपाईंका सबै खाताका लागि सुरक्षित भेरिफिकेसन कोड।';

  @override
  String get addInSeconds => 'केही सेकेन्डमै थप्नुहोस्';

  @override
  String get addInSecondsSubtitle =>
      'QR स्क्यान गर्नुहोस्, फोटो छान्नुहोस् वा कुञ्जी लेख्नुहोस्।';

  @override
  String get alwaysReady => 'जहिले पनि तयार';

  @override
  String get alwaysReadySubtitle => 'इन्टरनेट नभए पनि नयाँ कोड आउँछ।';

  @override
  String get privateByDesign => 'सुरुदेखि नै गोप्य';

  @override
  String get privateByDesignDesc =>
      'तपाईंका गोप्य कुञ्जी यही उपकरणमा इन्क्रिप्ट भएर रहन्छन्। खाता वा क्लाउड चाहिँदैन।';

  @override
  String get worksOffline => 'इन्टरनेट बिना पनि चल्छ';

  @override
  String get worksOfflineSubtitle => 'कोड बनाउन कुनै सर्भर चाहिँदैन।';

  @override
  String get deviceProtected => 'फोनको सुरक्षा';

  @override
  String get deviceProtectedSubtitle =>
      'स्क्रिन गोप्य राख्ने र फोनको लक प्रयोग गर्नुहोस्।';

  @override
  String get makeItYours => 'आफ्नो मनपर्ने बनाउनुहोस्';

  @override
  String get makeItYoursDesc => 'Authora लाई आफ्नो रुचिअनुसार मिलाउनुहोस्।';

  @override
  String get setProtection => 'आफ्ना खाताहरू सुरक्षित राख्नुहोस्';

  @override
  String get setProtectionDesc =>
      'स्क्रिन लक, बायोमेट्रिक्स वा एप पिनबाट एप पहुँच सुरक्षित गर्नुहोस्।';

  @override
  String get requireDeviceAuthOnboardingSubtitle =>
      'Authora खोल्न स्क्रिन लक वा बायोमेट्रिक्स, वा एप पिन प्रयोग गर्नुहोस्';

  @override
  String get authoraLocked => 'Authora लक छ';

  @override
  String get verifyIdentity => 'कोड हेर्न आफ्नो पहिचान प्रमाणित गर्नुहोस्।';

  @override
  String get authenticating => 'जाँच हुँदैछ…';

  @override
  String get retry => 'फेरि प्रयास गर्नुहोस्';

  @override
  String get unlock => 'खोल्नुहोस्';

  @override
  String get authNotCompleted => 'पहिचान प्रमाणित भएन।';

  @override
  String get couldNotLoadSecurity => 'सुरक्षा सेटिङ लोड गर्न सकिएन।';

  @override
  String get unlockReason => 'भेरिफिकेसन कोड हेर्न Authora खोल्नुहोस्';

  @override
  String get trashTitle => 'ट्र्यास';

  @override
  String get trashUpdated => 'ट्र्यास अपडेट भयो।';

  @override
  String get couldNotUpdateTrash => 'ट्र्यास अपडेट गर्न सकिएन।';

  @override
  String get couldNotLoadTrash => 'ट्र्यास लोड गर्न सकिएन।';

  @override
  String get restoreAction => 'फिर्ता ल्याउनुहोस्';

  @override
  String get deletePermanently => 'सधैँका लागि मेट्नुहोस्';

  @override
  String get deletePermanentlyTitle => 'सधैँका लागि मेट्ने?';

  @override
  String deletePermanentlyBody(String issuer, String label) {
    return '$issuer ($label) र यसको गोप्य कुञ्जी मेटेपछि फिर्ता ल्याउन सकिँदैन।';
  }

  @override
  String get trashEmpty => 'ट्र्यास खाली छ';

  @override
  String get trashEmptyBody =>
      'मेटिएका खाता तपाईंले सधैँका लागि नमेटेसम्म यहीँ रहन्छन्।';

  @override
  String get noQrInImage => 'यो फोटोमा QR कोड भेटिएन।';

  @override
  String get couldNotOpenPhotos => 'तपाईंका फोटोहरू खोल्न सकिएन।';

  @override
  String get weakKeyTitle => 'कमजोर कुञ्जी';

  @override
  String importAnyway(String message) {
    return '$message\n\nतैपनि थप्ने?';
  }

  @override
  String get importWeakKey => 'कमजोर कुञ्जी थप्नुहोस्';

  @override
  String get addAnAccount => 'खाता थप्नुहोस्';

  @override
  String get secretStaysEncrypted =>
      'तपाईंको गोप्य कुञ्जी यही फोनमा इन्क्रिप्ट भएर रहन्छ';

  @override
  String get closeAction => 'बन्द गर्नुहोस्';

  @override
  String get scanQr => 'QR स्क्यान';

  @override
  String get setupKey => 'सेटअप कुञ्जी';

  @override
  String get saveAccount => 'खाता सुरक्षित गर्नुहोस्';

  @override
  String get editAccount => 'सम्पादन';

  @override
  String get qrCodeAction => 'QR कोड';

  @override
  String get addTagAction => 'ट्याग थप्ने';

  @override
  String get tagsLabel => 'ट्यागहरू';

  @override
  String get addNewTag => 'नयाँ थप्नुहोस्';

  @override
  String get tagName => 'ट्यागको नाम';

  @override
  String get tagSaveFailed =>
      'ट्यागहरू सुरक्षित गर्न सकिएन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get tagsLoadFailed =>
      'ट्यागहरू लोड गर्न सकिएन। फेरि प्रयास गर्न थिच्नुहोस्।';

  @override
  String get allTags => 'सबै';

  @override
  String get accountLayout => 'खाताको दृश्य';

  @override
  String get showGridView => 'ग्रिड दृश्य';

  @override
  String get showListView => 'सूची दृश्य';

  @override
  String get closeSearch => 'खोज बन्द गर्नुहोस्';

  @override
  String get noMatchingAccounts => 'मिल्दो खाता भेटिएन';

  @override
  String get tagsHint => 'काम, व्यक्तिगत (अल्पविरामले छुट्याउनुहोस्)';

  @override
  String get notesLabel => 'नोटहरू';

  @override
  String get qrCodeDescription =>
      'यस QR कोडमा तपाईंको सेटअप की छ। अर्को उपकरणमा खाता थप्न स्क्यान गर्नुहोस्।';

  @override
  String get qrAuthRequired => 'सेटअप QR कोड देखाउन प्रमाणीकरण गर्नुहोस्।';

  @override
  String get accountDetailsFailed => 'यो खाता खोल्न सकिएन।';

  @override
  String get reviewService => 'सेवा';

  @override
  String get reviewAccount => 'खाता';

  @override
  String get reviewType => 'किसिम';

  @override
  String get reviewAlgorithm => 'एल्गोरिदम';

  @override
  String get reviewDigits => 'अंक';

  @override
  String get reviewPeriod => 'अवधि';

  @override
  String get reviewCounter => 'काउन्टर';

  @override
  String get standardLabel => 'सामान्य';

  @override
  String get readyToImport => 'थप्न तयार छ।';

  @override
  String get legacyFormat => 'पुरानो किसिम';

  @override
  String get keptForCompatibility => 'पुराना खातासँग मिल्ने गरी राखिएको हो।';

  @override
  String get weakSecret => 'कमजोर गोप्य कुञ्जी';

  @override
  String get weakRecommended => 'यो कुञ्जी चाहिनेभन्दा कमजोर छ।';

  @override
  String get importAction => 'थप्नुहोस्';

  @override
  String get readingCode => 'कोड पढ्दैछ…';

  @override
  String get placeQrInside => 'QR कोडलाई फ्रेमभित्र राख्नुहोस्';

  @override
  String get scanningOnlyDevice => 'स्क्यान तपाईंकै फोनमा हुन्छ';

  @override
  String get scanQrCode => 'QR कोड स्क्यान गर्नुहोस्';

  @override
  String get scanQrCodeSubtitle => 'क्यामेराले सेटअप QR कोड स्क्यान गर्नुहोस्';

  @override
  String get addFromGallery => 'ग्यालरीबाट थप्नुहोस्';

  @override
  String get addFromGallerySubtitle => 'फोनमा भएको QR कोडको फोटो छान्नुहोस्';

  @override
  String get enterSetupKey => 'सेटअप कुञ्जी लेख्नुहोस्';

  @override
  String get enterSetupKeySubtitle =>
      'सेवाको नाम र गोप्य कुञ्जी आफैँ लेख्नुहोस्';

  @override
  String get accountType => 'खाताको किसिम';

  @override
  String get totpLabel => 'समयअनुसार बदलिने (TOTP)';

  @override
  String get hotpLabel => 'गणनाअनुसार बदलिने (HOTP)';

  @override
  String get steamLabel => 'Steam Guard';

  @override
  String get enterServiceName => 'सेवाको नाम लेख्नुहोस्';

  @override
  String get serviceLabel => 'सेवा';

  @override
  String get serviceHint => 'GitHub, Dropbox, Microsoft…';

  @override
  String get enterAccountName => 'खाताको नाम लेख्नुहोस्';

  @override
  String get accountNameLabel => 'खाताको नाम';

  @override
  String get accountNameHint => 'name@example.com';

  @override
  String get enterSetupKeyValidation => 'सेटअप कुञ्जी लेख्नुहोस्';

  @override
  String get sharedSecret => 'साझा गोप्य कुञ्जी';

  @override
  String get setupKeyLabel => 'सेटअप कुञ्जी';

  @override
  String get steamHint => 'Steam को साझा गोप्य कुञ्जी';

  @override
  String get base32Hint => '८ वा बढी Base32 अक्षर';

  @override
  String get algorithmLabel => 'एल्गोरिदम';

  @override
  String get digitsLabel => 'अंक';

  @override
  String get periodSeconds => 'अवधि (सेकेन्ड)';

  @override
  String get periodHint => '30';

  @override
  String get initialCounter => 'सुरुको काउन्टर';

  @override
  String get counterHint => '0';

  @override
  String get steamNotice =>
      'यसले Steam Guard को लगइन कोड मात्र दिन्छ। ट्रेड र मार्केटको पुष्टि गर्न मिल्दैन।';

  @override
  String get showSetupKey => 'सेटअप कुञ्जी देखाउनुहोस्';

  @override
  String get showPassword => 'पासवर्ड देखाउनुहोस्';

  @override
  String get hidePassword => 'पासवर्ड लुकाउनुहोस्';

  @override
  String get hideSetupKey => 'सेटअप कुञ्जी लुकाउनुहोस्';

  @override
  String get protectionShowCodes => 'कोड देखाउनुहोस्';

  @override
  String get protectionEnablePreview => 'पहिल्यै देखाउनुहोस्';

  @override
  String get protectionDisable => 'बन्द गर्नुहोस्';

  @override
  String get disableDeviceAuthTitle => 'एप लक बन्द गर्ने?';

  @override
  String get disableScreenPrivacyTitle =>
      'स्क्रिन गोप्य राख्ने सुविधा बन्द गर्ने?';

  @override
  String get showCodesTitle => 'कोड देखाउने?';

  @override
  String get showNextCodeTitle => 'अर्को कोड देखाउने?';

  @override
  String get disableDeviceAuthBody =>
      'अनलक गरिएको उपकरणमा पहुँच हुने जोकोहीले पहिचान पुष्टि नगरी Authora खोल्न सक्छन्।';

  @override
  String get disableScreenPrivacyIos =>
      'एप स्विचरमा तपाईंका कोड र खाताको विवरण देखिन सक्छ।';

  @override
  String get disableScreenPrivacyAndroid =>
      'स्क्रिनसट, स्क्रिन रेकर्डिङ र एप स्विचरमा तपाईंका कोड र खाताको विवरण देखिन सक्छ।';

  @override
  String get showCodesBody =>
      'अहिलेका कोड ढाकिनुको साटो खुलेरै देखिन्छन्। छेउबाट स्क्रिन हेर्ने कसैले कोडको समय सकिनुअघि पढेर चलाउन सक्छ।';

  @override
  String get showNextBody =>
      'कोड चल्न सुरु हुनुअघि नै Authora ले अर्को कोड देखाउँछ। छेउबाट स्क्रिन हेर्ने कसैले त्यो पढेर समय आउँदा चलाउन सक्छ।';

  @override
  String get needVerifyIdentity =>
      'अगाडि बढ्न तपाईंले पहिचान प्रमाणित गर्नुपर्छ।';

  @override
  String get keepProtection => 'सुरक्षा नै राख्नुहोस्';

  @override
  String get msgCodeCopied => 'कोड कपी भयो';

  @override
  String get msgSetupPinFirst =>
      'पहिले फोनमा PIN, फिङ्गरप्रिन्ट वा Face ID सेट गर्नुहोस्।';

  @override
  String get msgAuthEnableLock => 'एप लक चालु गर्न पहिचान प्रमाणित गर्नुहोस्।';

  @override
  String get msgAuthDisableLock => 'एप लक बन्द गर्न पहिचान प्रमाणित गर्नुहोस्।';

  @override
  String get msgAppLockEnabled => 'एप लक चालु भयो';

  @override
  String get msgAppLockDisabled => 'एप लक बन्द भयो';

  @override
  String get msgAuthDisablePrivacy =>
      'स्क्रिन गोप्य राख्ने सुविधा बन्द गर्न पहिचान प्रमाणित गर्नुहोस्।';

  @override
  String get msgPrivacyEnabled => 'स्क्रिन गोप्य राख्ने सुविधा चालु भयो';

  @override
  String get msgPrivacyDisabled => 'स्क्रिन गोप्य राख्ने सुविधा बन्द भयो';

  @override
  String get msgAuthShowCodes => 'कोड देखाउन पहिचान प्रमाणित गर्नुहोस्।';

  @override
  String get msgCodesHidden => 'कोड लुकाइयो';

  @override
  String get msgCodesVisible => 'कोड देखाइयो';

  @override
  String get msgAuthShowNext => 'अर्को कोड देखाउन पहिचान प्रमाणित गर्नुहोस्।';

  @override
  String get msgNextEnabled => 'अर्को कोड देखाउने सुविधा चालु भयो';

  @override
  String get msgNextDisabled => 'अर्को कोड देखाउने सुविधा बन्द भयो';

  @override
  String get msgOnboardingComplete => 'सेटअप सकियो';

  @override
  String get msgSecurityUpdateFailed => 'सुरक्षा सेटिङ अपडेट गर्न सकिएन।';

  @override
  String codeGenerated(int counter) {
    return 'काउन्टर $counter को कोड बन्यो।';
  }

  @override
  String get manageTags => 'ट्याग व्यवस्थापन';

  @override
  String get manageTagsSubtitle =>
      'ट्याग बनाउनुहोस्, नाम बदल्नुहोस् र हटाउनुहोस्';

  @override
  String get renameTag => 'ट्यागको नाम बदल्नुहोस्';

  @override
  String get deleteTagTitle => 'ट्याग हटाउने?';

  @override
  String get deleteTagBody =>
      'यो ट्याग सबै खाताबाट हटाइनेछ। खाताहरू भल्टमा रहनेछन्।';

  @override
  String get noTagsYet => 'अहिलेसम्म कुनै ट्याग छैन';

  @override
  String get noTagsBody => 'आफ्ना खाताहरू व्यवस्थित गर्न ट्याग बनाउनुहोस्।';

  @override
  String get accountIcon => 'खाताको आइकन';

  @override
  String get changeIcon => 'आइकन बदल्नुहोस्';

  @override
  String get searchIcons => 'आइकन खोज्नुहोस्';

  @override
  String get automaticIcon => 'स्वचालित आइकन';

  @override
  String get noIconsFound => 'कुनै आइकन भेटिएन';

  @override
  String get accountInTrashTitle => 'रद्दीटोकरीमा पहिले नै छ';

  @override
  String accountInTrashBody(String issuer) {
    return '$issuer तपाईंको रद्दीटोकरीमा छ। फेरि प्रयोग गर्न पुनर्स्थापना गर्नुहोस्।';
  }

  @override
  String get accountAlreadyAddedTitle => 'पहिले नै थपिएको';

  @override
  String get accountAlreadyAddedBody => 'यो खाता पहिले नै तपाईंको सूचीमा छ।';

  @override
  String get restoreFromTrashAction => 'रद्दीटोकरीबाट पुनर्स्थापना गर्नुहोस्';

  @override
  String get moveToTrashTitle => 'रद्दीटोकरीमा सार्ने?';

  @override
  String moveToTrashBody(String issuer) {
    return '$issuer लाई रद्दीटोकरीमा सार्ने? तपाईं पछि पुनर्स्थापना गर्न सक्नुहुन्छ।';
  }

  @override
  String get moveToTrashAction => 'रद्दीटोकरीमा सार्नुहोस्';

  @override
  String get brandIconsCredit => 'ब्रान्ड आइकनहरू';

  @override
  String get vaultPasswordTitle => 'आफ्नो भल्ट पासवर्ड बनाउनुहोस्';

  @override
  String get vaultPasswordRules =>
      '८–६४ अक्षर प्रयोग गर्नुहोस्: एउटा ठूलो अक्षर, सानो अक्षर, अंक र विशेष चिन्ह आवश्यक छ।';

  @override
  String get vaultPasswordSetupHint =>
      'यो पासवर्डले तपाईंका सबै खाता कुञ्जी र इन्क्रिप्ट गरिएका निर्यात सुरक्षित गर्छ। यसलाई सुरक्षित राख्नुहोस्: यो पुनः प्राप्त गर्न सकिँदैन। एप पिन, स्क्रिन लक वा बायोमेट्रिक्स नभएका यन्त्रमा, Authora खोल्दा हरेक पटक यो प्रविष्ट गर्नुपर्छ।';

  @override
  String get vaultPasswordUnlockHint =>
      'सेटअप गर्दा बनाएको भल्ट पासवर्ड हाल्नुहोस्।';

  @override
  String get vaultPasswordOnboardingHint =>
      'सेटअप पूरा गर्दा भल्ट पासवर्ड बनाउनुहोस्। यसले सबै खाता कुञ्जी र .authora निर्यात सुरक्षित गर्छ।';

  @override
  String get vaultPasswordUnlockSubtitle =>
      'खाता कुञ्जी अनलक गर्न भल्ट पासवर्ड हाल्नुहोस्।';

  @override
  String get deviceLockRemovedNotice =>
      'यो फोनमा अब स्क्रिन लक छैन। आफ्नो भल्ट पासवर्ड प्रयोग गर्नुहोस्, त्यसपछि स्क्रिन लक वा एप पिन सेट गर्नुहोस्।';

  @override
  String get confirmVaultPasswordTitle => 'भल्ट पासवर्ड पुष्टि गर्नुहोस्';

  @override
  String get confirmAction => 'पुष्टि गर्नुहोस्';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get confirmPasswordLabel => 'पासवर्ड पुष्टि गर्नुहोस्';

  @override
  String get passwordRequired => 'आफ्नो पासवर्ड हाल्नुहोस्।';

  @override
  String get passwordMismatch => 'पासवर्डहरू मिलेनन्।';

  @override
  String get createPasswordAction => 'पासवर्ड बनाउनुहोस्';

  @override
  String get decryptAction => 'डिक्रिप्ट गर्नुहोस्';

  @override
  String get protectExportTitle => 'निर्यात सुरक्षित गर्नुहोस्';

  @override
  String get encryptExportAction => 'इन्क्रिप्ट गरी निर्यात गर्नुहोस्';

  @override
  String get exportPasswordHint =>
      'यो पासवर्ड सुरक्षित राख्नुहोस्: अर्को उपकरणमा फाइल आयात गर्न यो आवश्यक हुन्छ।';

  @override
  String get importPasswordHint =>
      'यो निर्यात इन्क्रिप्ट गर्दा प्रयोग गरेको पासवर्ड हाल्नुहोस्।';

  @override
  String get encryptedTransferTitle => 'इन्क्रिप्ट गरिएको .authora';

  @override
  String get encryptedTransferHint =>
      'भल्ट पासवर्ड प्रयोग गर्छ; अर्को उपकरणमा आयात गर्न यही पासवर्ड हाल्नुहोस्';

  @override
  String get decryptTransferTitle => '.authora फाइल डिक्रिप्ट गर्नुहोस्';

  @override
  String get passwordChecklistLength => '८–६४ अक्षर';

  @override
  String get passwordChecklistUppercase => 'एउटा ठूलो अक्षर (A–Z)';

  @override
  String get passwordChecklistLowercase => 'एउटा सानो अक्षर (a–z)';

  @override
  String get passwordChecklistNumber => 'एउटा अंक (0–9)';

  @override
  String get passwordChecklistSpecial => 'एउटा विशेष चिन्ह (जस्तै !@#)';

  @override
  String get passwordChecklistMatch => 'पासवर्डहरू मिल्छन्';

  @override
  String get passwordRequirementsNotMet => 'पासवर्डका सबै सर्त पूरा गर्नुहोस्।';

  @override
  String get vaultPasswordIncorrect =>
      'पासवर्ड मिलेन। आफ्नो भल्ट पासवर्ड फेरि हाल्नुहोस्।';

  @override
  String get biometricVaultUnlockTitle =>
      'स्क्रिन लक वा बायोमेट्रिक्सबाट भल्ट खोल्नुहोस्';

  @override
  String get biometricVaultUnlockHint =>
      'भल्ट पासवर्ड नहाली स्क्रिन लक वा बायोमेट्रिक्स प्रयोग गर्नुहोस्।';

  @override
  String get biometricVaultUnlockUnavailable =>
      'पहिले स्क्रिन लक वा बायोमेट्रिक्स सेटअप गर्नुहोस्।';

  @override
  String get pinCreateTitle => 'एप पिन बनाउनुहोस्';

  @override
  String get pinConfirmTitle => 'पिन पुष्टि गर्नुहोस्';

  @override
  String get pinEnterTitle => 'एप पिन प्रविष्ट गर्नुहोस्';

  @override
  String get pinSetupHint =>
      'एप पहुँच र संवेदनशील सेटिङहरू सुरक्षित गर्न छ अंक छान्नुहोस्।';

  @override
  String get pinUnlockHint =>
      'आफ्नो पहिचान पुष्टि गर्न Authora पिन प्रयोग गर्नुहोस्।';

  @override
  String get pinMismatch => 'पिनहरू मिलेनन्। फेरि प्रयास गर्नुहोस्।';

  @override
  String get pinIncorrect => 'गलत पिन। फेरि प्रयास गर्नुहोस्।';

  @override
  String get pinUnavailable =>
      'पिन जाँच वा बचत गर्न सकिएन। फेरि प्रयास गर्नुहोस्।';

  @override
  String pinRetryAfter(int seconds) {
    return 'धेरै प्रयास भए। $seconds सेकेन्डपछि फेरि प्रयास गर्नुहोस्।';
  }

  @override
  String pinRetryAfterMinutes(int minutes, int seconds) {
    return 'धेरै प्रयास भए। $minutes मिनेट $seconds सेकेन्डपछि फेरि प्रयास गर्नुहोस्।';
  }

  @override
  String pinDigitsEntered(int count) {
    return 'पिनका ६ मध्ये $count अंक प्रविष्ट भए';
  }

  @override
  String get pinDeleteDigit => 'अन्तिम अंक मेटाउनुहोस्';

  @override
  String get pinSetTitle => 'एप पिन राख्नुहोस्';

  @override
  String get pinChangeTitle => 'एप पिन बदल्नुहोस्';

  @override
  String get pinSettingHint =>
      'PIN बाट खोल्नुहोस् वा स्क्रिन लक वा बायोमेट्रिक्सको विकल्पको रूपमा प्रयोग गर्नुहोस्।';

  @override
  String get pinRemoveTitle => 'एप पिन हटाउनुहोस्';

  @override
  String get pinRemoveHint =>
      'PIN हटाउनुहोस्। स्क्रिन लक वा बायोमेट्रिक्स सक्षम भए एप लक चालु रहन्छ।';

  @override
  String get appAuthenticationUnavailable =>
      'पहिले स्क्रिन लक वा बायोमेट्रिक्स सेटअप गर्नुहोस्, वा एप पिन राख्नुहोस्।';

  @override
  String get deviceAuthPasswordNotice =>
      'स्क्रिन लक वा एप पिन नभएको अवस्थामा, Authora ले तपाईंलाई प्रमाणित गर्न वा अनलक गर्न आवश्यक पर्दा हरेक पटक भल्ट पासवर्ड सोध्नेछ।';

  @override
  String get useBiometrics => 'स्क्रिन लक वा बायोमेट्रिक्स प्रयोग गर्नुहोस्';

  @override
  String get useBiometricsHint =>
      'पहिले स्क्रिन लक वा बायोमेट्रिक्स प्रयास गर्नुहोस्; विकल्पको रूपमा PIN राख्नुहोस्।';

  @override
  String get biometricSwitchFailed =>
      'परिवर्तन गर्न सकिएन। उपकरण सेटिङमा स्क्रिन लक वा बायोमेट्रिक्स सेटअप गरी दुवै जाँच पूरा गर्नुहोस्।';

  @override
  String get decryptingVault => 'भल्ट डिक्रिप्ट हुँदैछ…';

  @override
  String get securingVault => 'तपाईंको भल्ट सुरक्षित गर्दैछौँ…';

  @override
  String get securingVaultHint =>
      'पासवर्ड सुरक्षा तयार गर्दैछौँ। केही सेकेन्ड लाग्न सक्छ।';

  @override
  String get decryptingVaultHint =>
      'तपाईंका खाताहरू सुरक्षित रूपमा तयार गर्दैछौँ।';

  @override
  String get onlineServiceIcons => 'अनलाइन सेवाका आइकनहरू';

  @override
  String get onlineServiceIconsDescription =>
      'thesvg.org बाट लोगो डाउनलोड गर्नुहोस्। यसले सेवाका नाम र तपाईंको IP ठेगाना साझा गर्छ। बन्द हुँदा नामको पहिलो अक्षर देखिन्छ।';

  @override
  String get usePin => 'PIN प्रयोग गर्नुहोस्';

  @override
  String get useVaultPassword => 'भल्ट पासवर्ड प्रयोग गर्नुहोस्';

  @override
  String get transferText => 'सादा पाठ (.txt)';

  @override
  String get transferTextHint =>
      'प्रत्येक लाइनमा खाताका ट्याग र नोटसहित एउटा otpauth URI';

  @override
  String get clearSearch => 'खोज हटाउनुहोस्';

  @override
  String get clearFilters => 'फिल्टर हटाउनुहोस्';

  @override
  String get noMatchingAccountsHint =>
      'अर्को नाम खोज्नुहोस् वा खोज र ट्याग हटाउनुहोस्।';

  @override
  String get accountsLoadFailed => 'खाताहरू लोड भएनन्';

  @override
  String get accountsLoadFailedHint => 'भल्ट खोल्न फेरि प्रयास गर्नुहोस्।';

  @override
  String codeExpiresIn(int seconds) {
    return '$seconds सेकेन्डमा नयाँ कोड आउँछ';
  }

  @override
  String secondsShort(int seconds) {
    return '$seconds से.';
  }

  @override
  String get scanQrHint => 'सेवाले देखाएको QR कोड स्क्यान गर्नुहोस्।';

  @override
  String get galleryQrHint => 'सुरक्षित QR कोड वा स्क्रिनसट छान्नुहोस्।';

  @override
  String get manualKeyHint => 'सेटअप कुञ्जी लेख्नुहोस् वा टाँस्नुहोस्।';

  @override
  String get securitySection => 'सुरक्षा';

  @override
  String get biometricsTitle => 'स्क्रिन लक वा बायोमेट्रिक्स';

  @override
  String get biometricsSettingHint =>
      'Authora खोल्न स्क्रिन लक, औँठाछाप वा अनुहार प्रयोग गर्नुहोस्।';

  @override
  String get appPinTitle => 'एप पिन';

  @override
  String get pinManageHint => 'आफ्नो एप पिन परिवर्तन वा हटाउनुहोस्।';

  @override
  String get privacySection => 'गोपनीयता';

  @override
  String get codesDisplaySection => 'कोड र प्रदर्शन';

  @override
  String get recommendedBackup => 'ब्याकअपको लागि सिफारिस';

  @override
  String get otherExportFormats => 'अन्य निर्यात ढाँचा';

  @override
  String get readableExportHint =>
      'यी फाइलहरू पासवर्डबिना पढ्न मिल्छ। निजी राख्नुहोस्।';

  @override
  String get removePinWithoutDeviceLockTitle => 'एप पिन हटाउने?';

  @override
  String get removePinWithoutDeviceLockMessage =>
      'यो यन्त्रमा स्क्रिन लक छैन। एप पिन बिना, Authora खोल्दा हरेक पटक तपाईंको भल्ट पासवर्ड चाहिनेछ। इन्क्रिप्टेड डाटाबेस सुरक्षित रहन्छ।';

  @override
  String get removePinSwitchToScreenLockTitle => 'एप पिन हटाउने?';

  @override
  String get removePinSwitchToScreenLockMessage =>
      'एप लक चालु रहन्छ। पिन हटाएपछि, Authora खोल्न आफ्नो फोनको स्क्रिन लक वा बायोमेट्रिक्स प्रयोग गर्नुहोस्।';

  @override
  String get appLockExplanation =>
      'तपाईंको स्क्रिन लक वा बायोमेट्रिक्स, वा एप पिन सक्षम भएमा एप लक चालु हुन्छ।';

  @override
  String get vaultMissingTitle => 'सुरक्षित खाताहरू भेटिएनन्';

  @override
  String get vaultMissingExplanation =>
      'यो इन्स्टलको इन्क्रिप्टेड डाटाबेस छैन, त्यसैले यहाँ सुरक्षित खाताहरू खोल्न सकिँदैन। Authora फेरि सेटअप गर्नुहोस्, त्यसपछि .authora ब्याकअपबाट खाताहरू पुनःस्थापना गर्नुहोस्।';

  @override
  String get vaultMissingError =>
      'यो इन्स्टलमा तपाईंका सुरक्षित खाताहरू उपलब्ध छैनन्।';

  @override
  String get vaultResetAction => 'Authora रिसेट गर्नुहोस्';

  @override
  String get vaultResetConfirmTitle => 'Authora रिसेट गर्ने हो?';

  @override
  String get vaultResetConfirmMessage =>
      'इन्क्रिप्टेड डाटाबेस नभएकाले यो इन्स्टलबाट तपाईंका सुरक्षित खाताहरू गइसकेका छन्। यसले बाँकी रहेका सुरक्षा सेटिङहरू मात्र हटाउँछ, ताकि Authora फेरि सेटअप गर्न सकियोस्। पछि .authora ब्याकअपबाट खाताहरू पुनःस्थापना गर्न सकिन्छ।';

  @override
  String get vaultResetConfirmAction => 'रिसेट गरेर फेरि सेटअप गर्नुहोस्';

  @override
  String get accountMenuManageSection => 'व्यवस्थापन';

  @override
  String get accountMenuShareSection => 'साझा';

  @override
  String get accountMenuDangerSection => 'खतरा';

  @override
  String get transferExportSection => 'निर्यात';

  @override
  String get transferImportSection => 'आयात';
}
