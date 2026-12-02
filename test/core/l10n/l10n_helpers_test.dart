import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/l10n/app_localizations_ne.dart';
import 'package:material_ui/material_ui.dart';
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
        'स्क्रिन गोप्य राख्ने सुविधा बन्द भयो',
      );
      expect(
        localizeMessage(ne, 'Verification codes hidden'),
        'कोड लुकाइयो',
      );
      expect(
        localizeMessage(
          ne,
          'Set up a device PIN, fingerprint, or Face ID first.',
        ),
        'पहिले फोनमा PIN, फिङ्गरप्रिन्ट वा Face ID सेट गर्नुहोस्।',
      );
    });

    test('translates parameterized generation messages', () {
      expect(
        localizeMessage(en, 'Code generated for counter 8.'),
        'Code generated for counter 8.',
      );
      expect(
        localizeMessage(ne, 'Code generated for counter 8.'),
        'काउन्टर 8 को कोड बन्यो।',
      );
    });

    test('translates backup validation and vault password messages', () {
      expect(
        localizeMessage(ne, 'Notes can be at most 10,000 characters.'),
        ne.notesTooLong,
      );
      expect(
        localizeMessage(ne, 'A backup can hold at most 1,000 accounts.'),
        ne.transferTooManyAccounts,
      );
      expect(
        localizeMessage(ne, 'An account ID is too long to export.'),
        ne.transferAccountIdTooLong,
      );
      expect(
        localizeMessage(
          ne,
          'The backup is too large. Keep it under 5 MB.',
        ),
        ne.transferExportTooLarge,
      );
      expect(
        localizeMessage(
          ne,
          'Notes for account GitHub (dev@example.com) are too long. '
          'Notes can be at most 10,000 characters.',
        ),
        ne.transferNotesTooLong('GitHub', 'dev@example.com'),
      );
      expect(
        localizeMessage(ne, 'Incorrect vault password.'),
        ne.vaultPasswordIncorrect,
      );
    });
  });
}
