import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/l10n/app_localizations_en.dart';
import 'package:auth_app/l10n/app_localizations_ne.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveAppLocale', () {
    test('maps stored codes to locales', () {
      expect(resolveAppLocale('en'), const Locale('en'));
      expect(resolveAppLocale('ne'), const Locale('ne'));
    });

    test('system and unknown codes defer to the platform locale', () {
      expect(resolveAppLocale('system'), isNull);
      expect(resolveAppLocale(''), isNull);
    });
  });

  group('localizeMessage', () {
    final en = AppLocalizationsEn();
    final ne = AppLocalizationsNe();

    test('falls back to the saved confirmation in English', () {
      expect(localizeMessage(en, null), 'Changes saved.');
    });

    test('passes unknown domain messages through unchanged', () {
      expect(localizeMessage(en, 'Only 40 bits.'), 'Only 40 bits.');
      expect(localizeMessage(ne, 'Only 40 bits.'), 'Only 40 bits.');
    });

    test('translates known settings messages', () {
      expect(
        localizeMessage(ne, 'Screen privacy disabled'),
        'स्क्रिन गोपनीयता असक्षम भयो',
      );
      expect(
        localizeMessage(ne, 'Verification codes hidden'),
        'प्रमाणीकरण कोड लुकाइयो',
      );
      expect(
        localizeMessage(
          ne,
          'Set up a device PIN, fingerprint, or Face ID first.',
        ),
        'पहिले उपकरण PIN, फिङ्गरप्रिन्ट, वा Face ID सेट गर्नुहोस्।',
      );
    });

    test('translates parameterized generation messages', () {
      expect(
        localizeMessage(en, 'Code generated for counter 8.'),
        'Code generated for counter 8.',
      );
      expect(
        localizeMessage(ne, 'Code generated for counter 8.'),
        'काउन्टर 8 का लागि कोड उत्पन्न भयो।',
      );
    });
  });
}
