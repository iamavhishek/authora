// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'Tokn';

  @override
  String get settingsTitle => 'सेटिङहरू';

  @override
  String get appearanceSection => 'देखावट';

  @override
  String get appTheme => 'एप थिम';

  @override
  String get appThemeSubtitle => 'Tokn कस्तो देखिने छनौट गर्नुहोस्';

  @override
  String get themeSystem => 'सिस्टम';

  @override
  String get themeLight => 'उज्यालो';

  @override
  String get themeDark => 'अँध्यारो';

  @override
  String get accentColor => 'एक्सेन्ट रङ';

  @override
  String get accentDevice => 'उपकरण';

  @override
  String get accentEmerald => 'एमराल्ड';

  @override
  String get accentMint => 'मिन्ट';

  @override
  String get accentCyan => 'सियान';

  @override
  String get accentOcean => 'ओसन';

  @override
  String get accentIndigo => 'इन्डिगो';

  @override
  String get accentViolet => 'भायोलेट';

  @override
  String get accentPurple => 'पर्पल';

  @override
  String get accentMagenta => 'म्याजेन्टा';

  @override
  String get accentSunset => 'सनसेट';

  @override
  String get accentAmber => 'एम्बर';

  @override
  String get accentRose => 'रोज';

  @override
  String get accentCrimson => 'क्रिमसन';

  @override
  String get securityPrivacySection => 'सुरक्षा र गोपनीयता';

  @override
  String get requireDeviceAuth => 'उपकरण प्रमाणीकरण आवश्यक';

  @override
  String get requireDeviceAuthSubtitle =>
      'Tokn खोल्न बायोमेट्रिक्स वा उपकरण PIN प्रयोग गर्नुहोस्';

  @override
  String get screenPrivacy => 'स्क्रिन गोपनीयता';

  @override
  String get screenPrivacyUnavailable =>
      'यो प्लेटफर्ममा स्क्रिन गोपनीयता उपलब्ध छैन';

  @override
  String get screenPrivacyIos => 'एप स्विचरमा Tokn लुकाउनुहोस्';

  @override
  String get screenPrivacyAndroid =>
      'पूर्वावलोकन लुकाउनुहोस् र स्क्रिनसट तथा रेकर्डिङ रोक्नुहोस्';

  @override
  String get hideCodes => 'प्रमाणीकरण कोड लुकाउनुहोस्';

  @override
  String get hideCodesSubtitle => 'कोडहरू ### ### रूपमा देखाउनुहोस्';

  @override
  String get showNextCode => 'अर्को कोड देखाउनुहोस्';

  @override
  String get showNextCodeSubtitle => 'हालको कोडपछिको कोड पूर्वावलोकन गर्नुहोस्';

  @override
  String get dataSection => 'डाटा';

  @override
  String get trashSubtitle =>
      'खाताहरू पुनर्स्थापना वा स्थायी रूपमा मेटाउनुहोस्';

  @override
  String get aboutSection => 'बारेमा';

  @override
  String get localEncryptedStorage => 'स्थानीय इन्क्रिप्टेड भण्डारण';

  @override
  String get localEncryptedStorageSubtitle =>
      'गोप्य कोडहरू यो उपकरण कहिल्यै छोड्दैनन्';

  @override
  String get versionNumber => 'संस्करण 1.0.0';

  @override
  String get languageSection => 'भाषा';

  @override
  String get appLanguage => 'एप भाषा';

  @override
  String get appLanguageSubtitle => 'आफ्नो मनपर्ने भाषा छनौट गर्नुहोस्';

  @override
  String get languageSystem => 'सिस्टम पूर्वनिर्धारित';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageNepali => 'नेपाली';

  @override
  String get couldNotSaveSettings => 'सेटिङहरू बचत गर्न सकिएन।';

  @override
  String get settingsTooltip => 'सेटिङहरू';

  @override
  String get verificationCodes => 'प्रमाणीकरण कोडहरू';

  @override
  String get tapToCopy => 'प्रतिलिपि गर्न कोडमा ट्याप गर्नुहोस्';

  @override
  String get searchAccounts => 'खाताहरू खोज्नुहोस्';

  @override
  String get addAccount => 'खाता थप्नुहोस्';

  @override
  String get changesSaved => 'परिवर्तनहरू बचत भए।';

  @override
  String get couldNotUpdateAccount => 'खाता अद्यावधिक गर्न सकिएन।';

  @override
  String get showCodesInSettings =>
      'प्रतिलिपि गर्न सेटिङहरूमा प्रमाणीकरण कोडहरू देखाउनुहोस्।';

  @override
  String codeCopied(String issuer) {
    return '$issuer कोड प्रतिलिपि भयो';
  }

  @override
  String get generateToReveal => 'देखाउन कोड उत्पन्न गर्नुहोस्';

  @override
  String counterLabel(int counter) {
    return 'काउन्टर $counter';
  }

  @override
  String get generateNextCode => 'अर्को कोड उत्पन्न गर्नुहोस्';

  @override
  String get forgetPin => 'PIN बिर्सनुहोस्';

  @override
  String get removeSavedPin => 'बचत गरिएको PIN हटाउनुहोस्';

  @override
  String get removeSavedPinTitle => 'बचत गरिएको PIN हटाउने?';

  @override
  String get removeSavedPinBody => 'यसको सट्टा एपले हरेक पटक PIN सोध्नेछ।';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get remove => 'हटाउनुहोस्';

  @override
  String get enterPinToReveal => 'कोड हेर्न PIN हाल्नुहोस्';

  @override
  String get enterPinRequired => 'PIN हाल्नुहोस्';

  @override
  String get digitsOnly => 'अंक मात्र';

  @override
  String get atLeast4Digits => 'कम्तीमा 4 अंक';

  @override
  String get atMost16Digits => 'बढीमा 16 अंक';

  @override
  String get pinHint => 'PIN';

  @override
  String get reveal => 'देखाउनुहोस्';

  @override
  String get savePinInVault => 'इन्क्रिप्टेड भल्टमा PIN बचत गर्नुहोस्';

  @override
  String get enterPinFirst => 'पहिले PIN हाल्नुहोस्।';

  @override
  String get savePinTitle => 'यो PIN बचत गर्ने?';

  @override
  String get savePinBody =>
      'अनलक गरिएको भल्ट भएको जो कोहीले PIN नजानी कोडहरू बनाउन सक्नेछ। PIN इन्क्रिप्टेड भल्टभित्र मात्र राखिन्छ। पहिले तपाईंले उपकरण प्रमाणीकरण गर्नुपर्नेछ।';

  @override
  String get savePin => 'PIN बचत गर्नुहोस्';

  @override
  String get resyncCounterAction => 'काउन्टर मिलाउनुहोस्…';

  @override
  String get resyncCounterTitle => 'काउन्टर मिलाउनुहोस्';

  @override
  String get enterNextCounter =>
      'आफ्नो प्रदायकबाट अर्को काउन्टर मान हाल्नुहोस्।';

  @override
  String currentCounterEnterHigher(int counter) {
    return 'हालको काउन्टर: $counter। अगाडि बढ्न उच्च मान हाल्नुहोस्।';
  }

  @override
  String get counterField => 'काउन्टर';

  @override
  String get allowBackward =>
      'पछाडि फर्कन अनुमति दिनुहोस् (पुनः प्रयोग जोखिम — उपकरण प्रमाणीकरण आवश्यक)';

  @override
  String get save => 'बचत गर्नुहोस्';

  @override
  String get nextLabel => 'अर्को';

  @override
  String get moveToTrash => 'ट्र्यासमा सार्नुहोस्';

  @override
  String get noAccountsYet => 'अहिलेसम्म कुनै खाता छैन';

  @override
  String get noAccountsBody =>
      'घुम्ने प्रमाणीकरण कोडहरू बनाउन QR कोड स्क्यान गर्नुहोस् वा सेटअप कुञ्जी हाल्नुहोस्।';

  @override
  String get addFirstAccount => 'आफ्नो पहिलो खाता थप्नुहोस्';

  @override
  String get onboardingSaveFailed => 'सेटअप बचत गर्न सकिएन।';

  @override
  String get back => 'पछाडि';

  @override
  String get continueAction => 'जारी राख्नुहोस्';

  @override
  String get finishSetup => 'सेटअप समाप्त गर्नुहोस्';

  @override
  String pageOf(int current, int total) {
    return '$total मध्ये $current';
  }

  @override
  String get welcomeTitle => 'तपाईंका कोडहरू, झन्झटबिना';

  @override
  String get welcomeDesc =>
      'Tokn ले तपाईंले पहिले नै प्रयोग गर्ने खाताहरूका लागि सुरक्षित प्रमाणीकरण कोडहरू बनाउँछ।';

  @override
  String get addInSeconds => 'सेकेन्डमै थप्नुहोस्';

  @override
  String get addInSecondsSubtitle =>
      'QR कोड स्क्यान गर्नुहोस्, तस्बिर छान्नुहोस्, वा कुञ्जी हाल्नुहोस्।';

  @override
  String get alwaysReady => 'सधैँ तयार';

  @override
  String get alwaysReadySubtitle => 'अफलाइन हुँदा पनि ताजा प्रमाणीकरण कोडहरू।';

  @override
  String get privateByDesign => 'डिजाइनदेखि नै निजी';

  @override
  String get privateByDesignDesc =>
      'तपाईंका खाता गोप्य कोडहरू यसै उपकरणमा इन्क्रिप्टेड रहन्छन्। Tokn लाई खाता वा क्लाउड जडान चाहिँदैन।';

  @override
  String get worksOffline => 'अफलाइन काम गर्छ';

  @override
  String get worksOfflineSubtitle =>
      'कोड बनाउने काम सर्भरमा कहिल्यै निर्भर हुँदैन।';

  @override
  String get deviceProtected => 'उपकरण सुरक्षित';

  @override
  String get deviceProtectedSubtitle =>
      'स्क्रिन गोपनीयता र उपकरण प्रमाणीकरण प्रयोग गर्नुहोस्।';

  @override
  String get makeItYours => 'यसलाई आफ्नो बनाउनुहोस्';

  @override
  String get makeItYoursDesc =>
      'प्रदर्शन मोड र एक्सेन्ट छान्नुहोस्। यी पछि सेटिङहरूमा परिवर्तन गर्न सक्नुहुन्छ।';

  @override
  String get setProtection => 'आफ्नो सुरक्षा सेट गर्नुहोस्';

  @override
  String get setProtectionDesc =>
      'यो फोनमा Tokn ले कोडहरू कसरी सुरक्षित गर्छ छान्नुहोस्।';

  @override
  String get requireDeviceAuthOnboardingSubtitle =>
      'बायोमेट्रिक्स, PIN, वा उपकरण पासवर्ड प्रयोग गर्नुहोस्';

  @override
  String get toknLocked => 'Tokn लक छ';

  @override
  String get verifyIdentity =>
      'आफ्ना कोडहरू हेर्न आफ्नो पहिचान प्रमाणित गर्नुहोस्।';

  @override
  String get authenticating => 'प्रमाणीकरण हुँदैछ…';

  @override
  String get retry => 'पुनः प्रयास';

  @override
  String get unlock => 'अनलक';

  @override
  String get authNotCompleted => 'प्रमाणीकरण पूरा भएन।';

  @override
  String get couldNotLoadSecurity => 'सुरक्षा सेटिङहरू लोड गर्न सकिएन।';

  @override
  String get unlockReason => 'प्रमाणीकरण कोडहरू हेर्न Tokn अनलक गर्नुहोस्';

  @override
  String get trashTitle => 'ट्र्यास';

  @override
  String get trashUpdated => 'ट्र्यास अद्यावधिक भयो।';

  @override
  String get couldNotUpdateTrash => 'ट्र्यास अद्यावधिक गर्न सकिएन।';

  @override
  String get couldNotLoadTrash => 'ट्र्यास लोड गर्न सकिएन।';

  @override
  String get restoreAction => 'पुनर्स्थापना';

  @override
  String get deletePermanently => 'स्थायी रूपमा मेटाउनुहोस्';

  @override
  String get deletePermanentlyTitle => 'स्थायी रूपमा मेटाउने?';

  @override
  String deletePermanentlyBody(String issuer, String label) {
    return '$issuer ($label) र यसको गोप्य कोड पुनः प्राप्त गर्न सकिँदैन।';
  }

  @override
  String get trashEmpty => 'ट्र्यास खाली छ';

  @override
  String get trashEmptyBody =>
      'स्थायी रूपमा नहटाएसम्म मेटिएका खाताहरू यहाँ देखिनेछन्।';

  @override
  String get noQrInImage => 'त्यो तस्बिरमा कुनै QR कोड भेटिएन।';

  @override
  String get weakKeyTitle => 'कमजोर कुञ्जी';

  @override
  String importAnyway(String message) {
    return '$message\n\nतैपनि आयात गर्ने?';
  }

  @override
  String get importWeakKey => 'कमजोर कुञ्जी आयात गर्नुहोस्';

  @override
  String get addAnAccount => 'खाता थप्नुहोस्';

  @override
  String get secretStaysEncrypted =>
      'तपाईंको गोप्य कोड यसै उपकरणमा इन्क्रिप्टेड रहन्छ';

  @override
  String get closeAction => 'बन्द गर्नुहोस्';

  @override
  String get scanQr => 'QR स्क्यान';

  @override
  String get setupKey => 'सेटअप कुञ्जी';

  @override
  String get saveAccount => 'खाता बचत गर्नुहोस्';

  @override
  String get reviewService => 'सेवा';

  @override
  String get reviewAccount => 'खाता';

  @override
  String get reviewType => 'प्रकार';

  @override
  String get reviewAlgorithm => 'एल्गोरिदम';

  @override
  String get reviewDigits => 'अंक';

  @override
  String get reviewPeriod => 'अवधि';

  @override
  String get reviewCounter => 'काउन्टर';

  @override
  String get standardLabel => 'मानक';

  @override
  String get readyToImport => 'आयात गर्न तयार।';

  @override
  String get legacyFormat => 'लेगासी ढाँचा';

  @override
  String get keptForCompatibility => 'अनुकूलताका लागि राखिएको।';

  @override
  String get weakSecret => 'कमजोर गोप्य कोड';

  @override
  String get weakRecommended => 'यो कुञ्जी सिफारिस गरिएको भन्दा कमजोर छ।';

  @override
  String get importAction => 'आयात गर्नुहोस्';

  @override
  String get readingCode => 'कोड पढ्दै…';

  @override
  String get placeQrInside => 'QR कोड फ्रेमभित्र राख्नुहोस्';

  @override
  String get scanningOnlyDevice => 'स्क्यानिङ तपाईंको उपकरणमै मात्र हुन्छ';

  @override
  String get scanQrCode => 'QR कोड स्क्यान गर्नुहोस्';

  @override
  String get scanQrCodeSubtitle =>
      'सेटअप कोड स्क्यान गर्न क्यामेरा प्रयोग गर्नुहोस्';

  @override
  String get addFromGallery => 'ग्यालरीबाट थप्नुहोस्';

  @override
  String get addFromGallerySubtitle => 'फोनबाट QR कोड तस्बिर छान्नुहोस्';

  @override
  String get enterSetupKey => 'सेटअप कुञ्जी हाल्नुहोस्';

  @override
  String get enterSetupKeySubtitle => 'सेवा विवरण र गोप्य कोड आफैँ लेख्नुहोस्';

  @override
  String get accountType => 'खाता प्रकार';

  @override
  String get totpLabel => 'समय-आधारित (TOTP)';

  @override
  String get hotpLabel => 'काउन्टर-आधारित (HOTP)';

  @override
  String get steamLabel => 'Steam Guard';

  @override
  String get motpLabel => 'Mobile-OTP (लेगासी)';

  @override
  String get yaotpLabel => 'Yandex Key (लेगासी)';

  @override
  String get enterServiceName => 'सेवा नाम हाल्नुहोस्';

  @override
  String get serviceLabel => 'सेवा';

  @override
  String get serviceHint => 'GitHub, Dropbox, Microsoft…';

  @override
  String get enterAccountName => 'खाता नाम हाल्नुहोस्';

  @override
  String get accountNameLabel => 'खाता नाम';

  @override
  String get accountNameHint => 'name@example.com';

  @override
  String get enterSetupKeyValidation => 'सेटअप कुञ्जी हाल्नुहोस्';

  @override
  String get sharedSecret => 'साझा गोप्य कोड';

  @override
  String get initSecret => 'Init गोप्य कोड (कम्तीमा 16 वर्ण)';

  @override
  String get yandexPayload => 'Yandex पेलोड वा कच्चा कुञ्जी';

  @override
  String get setupKeyLabel => 'सेटअप कुञ्जी';

  @override
  String get motpHint => 'केस-सेन्सिटिभ; कम्तीमा 16 वर्ण';

  @override
  String get steamHint => 'Steam साझा गोप्य कोड';

  @override
  String get base32Hint => '8 वा बढी Base32 वर्ण';

  @override
  String get algorithmLabel => 'एल्गोरिदम';

  @override
  String get digitsLabel => 'अंक';

  @override
  String get periodSeconds => 'अवधि (सेकेन्ड)';

  @override
  String get periodHint => '30';

  @override
  String get initialCounter => 'सुरुआती काउन्टर';

  @override
  String get counterHint => '0';

  @override
  String get pinOptional => 'PIN (वैकल्पिक)';

  @override
  String get pinOptionalFull => 'PIN (पूर्ण पेलोडका लागि वैकल्पिक)';

  @override
  String get pinHintDefault => 'हरेक पटक सोध्न खाली छोड्नुहोस्';

  @override
  String get pinHintYandex =>
      'कच्चा कुञ्जीका लागि PIN लम्बाइ तोक्न आवश्यक; भण्डारण गरिँदैन';

  @override
  String get steamNotice =>
      'Steam Guard अफलाइन लगइन कोड मात्र। ट्रेड र बजार पुष्टिहरू समर्थित छैनन्।';

  @override
  String get motpNotice =>
      'Mobile-OTP अनुकूलताका लागि राखिएको लेगासी ढाँचा हो (MD5, 64-bit गोप्य कोड)। नयाँ खाताका लागि समय-आधारित कोड प्रयोग गर्नुहोस्।';

  @override
  String get yaotpNotice =>
      'लेगासी Yandex Key पेलोड। मानक Yandex TOTP कोडहरू साधारण समय-आधारित खाताका रूपमा आयात हुन्छन्।';

  @override
  String get showSetupKey => 'सेटअप कुञ्जी देखाउनुहोस्';

  @override
  String get hideSetupKey => 'सेटअप कुञ्जी लुकाउनुहोस्';

  @override
  String get protectionShowCodes => 'कोड देखाउनुहोस्';

  @override
  String get protectionEnablePreview => 'पूर्वावलोकन सक्षम गर्नुहोस्';

  @override
  String get protectionDisable => 'असक्षम गर्नुहोस्';

  @override
  String get disableDeviceAuthTitle => 'उपकरण प्रमाणीकरण असक्षम गर्ने?';

  @override
  String get disableScreenPrivacyTitle => 'स्क्रिन गोपनीयता असक्षम गर्ने?';

  @override
  String get showCodesTitle => 'प्रमाणीकरण कोडहरू देखाउने?';

  @override
  String get showNextCodeTitle => 'अर्को कोड देखाउने?';

  @override
  String get disableDeviceAuthBody =>
      'अनलक फोनमा पहुँच भएको जो कोहीले पहिचान प्रमाणित नगरी Tokn खोल्न र तपाईंका खाताहरू हेर्न सक्छ। तपाईंको खाता भल्टलाई अब उपकरण प्रमाणीकरण आवश्यक पर्नेछैन।';

  @override
  String get disableScreenPrivacyIos =>
      'एप-स्विचर पूर्वावलोकनमा तपाईंका प्रमाणीकरण कोड र खाता विवरण देखिन सक्छन्।';

  @override
  String get disableScreenPrivacyAndroid =>
      'स्क्रिनसट, स्क्रिन रेकर्डिङ र एप-स्विचर पूर्वावलोकनमा तपाईंका कोड र खाता विवरण देखिन सक्छन्।';

  @override
  String get showCodesBody =>
      'तपाईंका हालका कोड मास्कको सट्टा देखिनेछन्। तपाईंको स्क्रिन हेर्ने व्यक्तिले कोड सकिनुअघि पढेर प्रयोग गर्न सक्छ।';

  @override
  String get showNextBody =>
      'Tokn ले सक्रिय हुनुअघि आउने कोड पूर्वावलोकन गर्नेछ। तपाईंको स्क्रिन हेर्ने व्यक्तिले त्यसको पालो आउँदा पढेर प्रयोग गर्न सक्छ।';

  @override
  String get needVerifyIdentity =>
      'अगाडि बढ्न तपाईंले आफ्नो पहिचान प्रमाणित गर्नुपर्नेछ।';

  @override
  String get keepProtection => 'सुरक्षा राख्नुहोस्';

  @override
  String get msgCodeCopied => 'कोड प्रतिलिपि भयो';

  @override
  String get msgSetupPinFirst =>
      'पहिले उपकरण PIN, फिङ्गरप्रिन्ट, वा Face ID सेट गर्नुहोस्।';

  @override
  String get msgAuthEnableLock => 'एप लक सक्षम गर्न प्रमाणीकरण गर्नुहोस्।';

  @override
  String get msgAuthDisableLock => 'एप लक असक्षम गर्न प्रमाणीकरण गर्नुहोस्।';

  @override
  String get msgAppLockEnabled => 'एप लक सक्षम भयो';

  @override
  String get msgAppLockDisabled => 'एप लक असक्षम भयो';

  @override
  String get msgAuthDisablePrivacy =>
      'स्क्रिन गोपनीयता असक्षम गर्न प्रमाणीकरण गर्नुहोस्।';

  @override
  String get msgPrivacyEnabled => 'स्क्रिन गोपनीयता सक्षम भयो';

  @override
  String get msgPrivacyDisabled => 'स्क्रिन गोपनीयता असक्षम भयो';

  @override
  String get msgAuthShowCodes => 'प्रमाणीकरण कोड देखाउन प्रमाणीकरण गर्नुहोस्।';

  @override
  String get msgCodesHidden => 'प्रमाणीकरण कोड लुकाइयो';

  @override
  String get msgCodesVisible => 'प्रमाणीकरण कोड देखाइयो';

  @override
  String get msgAuthShowNext => 'अर्को कोड देखाउन प्रमाणीकरण गर्नुहोस्।';

  @override
  String get msgNextEnabled => 'अर्को कोड पूर्वावलोकन सक्षम भयो';

  @override
  String get msgNextDisabled => 'अर्को कोड पूर्वावलोकन असक्षम भयो';

  @override
  String get msgOnboardingComplete => 'सेटअप पूरा भयो';

  @override
  String get msgSecurityUpdateFailed =>
      'सुरक्षा सेटिङहरू अद्यावधिक गर्न सकिएन।';

  @override
  String codeGenerated(int counter) {
    return 'काउन्टर $counter का लागि कोड उत्पन्न भयो।';
  }
}
