import 'package:auth_app/data/services/enrollment_parser.dart';
import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/two_fas_fixture.dart';

void main() {
  const parser = EnrollmentParser();

  test('accepts the complete 2FAS URI with codeDisplay metadata', () {
    final result = parser.parse(twoFasTestUri);
    expect(result.failure, isNull);
    final draft = result.draft!;
    expect(draft.account.issuer, '2FAS');
    expect(draft.account.label, 'Test token');
    expect(draft.account.secret, '2FASTEST');
    expect(draft.requiresWeakConfirmation, isTrue);
    final config = draft.account.config as TotpConfig;
    expect(config.algorithm, HashAlgorithm.sha1);
    expect(config.digits, 6);
    expect(config.periodSeconds, 30);
  });

  test('native mOTP URI preserves authority-based issuer and account', () {
    final result = parser.parse(
      'motp://Example:user?secret=7ac61d4736f51a2b',
    );
    expect(result.failure, isNull);
    expect(result.draft!.account.issuer, 'Example');
    expect(result.draft!.account.label, 'user');
  });

  test('issuer-less and service-only standard URIs are accepted', () {
    for (final label in ['user', 'Example:']) {
      final result = parser.parse('otpauth://totp/$label?secret=2FASTEST');
      expect(result.failure, isNull);
      expect(result.draft!.account.label, isNotEmpty);
      expect(result.draft!.account.issuer, isNotEmpty);
    }
  });

  test('Steam flag routes Base32 secrets to Steam', () {
    final result = parser.parse(
      'otpauth://totp/Example:user?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&steam',
    );
    expect(result.failure, isNull);
    expect(result.draft!.account.config, isA<SteamConfig>());
  });

  test('raw Yandex keys require explicit PIN length metadata', () {
    const key = 'LA2V6KMCGYMWWVEW64RNP3JA3I';
    final result = parser.parse(
      'otpauth://yaotp/user?secret=$key&pin_length=4',
    );
    expect(result.failure, isNull);
    expect((result.draft!.account.config as YaotpConfig).pinLength, 4);
    expect(parser.parse('otpauth://yaotp/user?secret=$key').failure, isNotNull);
  });

  test('digit ranges match TOTP 6–10 and HOTP 6–8', () {
    for (var digits = 6; digits <= 10; digits++) {
      expect(
        parser
            .parse(
              'otpauth://totp/Example:user?secret=2FASTEST&digits=$digits',
            )
            .failure,
        isNull,
      );
    }
    expect(
      parser
          .parse(
            'otpauth://hotp/Example:user?secret=2FASTEST&digits=7&counter=0',
          )
          .failure,
      isNull,
    );
    expect(
      parser
          .parse(
            'otpauth://hotp/Example:user?secret=2FASTEST&digits=9&counter=0',
          )
          .failure,
      isNotNull,
    );
  });

  test('Steam Base32 URI is normalized to Base64 and marked proprietary', () {
    final draft = parser
        .parse(
          'otpauth://totp/Steam:user?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&encoder=steam',
        )
        .draft!;
    expect(draft.account.secret, 'MTIzNDU2Nzg5MDEyMzQ1Njc4OTA=');
    expect(draft.legacyMessage, isNotNull);
  });

  test('Yandex enrollment works without embedding the user PIN in QR data', () {
    final result = parser.parse(
      'otpauth://yaotp/user?secret=LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI',
    );
    expect(result.failure, isNull);
    expect((result.draft!.account.config as YaotpConfig).pinLength, 4);
    expect(result.draft!.account.storedPin, isNull);
  });

  test('mOTP import never silently saves a supplied PIN', () {
    final draft = parser
        .parse('otpauth://motp/Example:user?secret=7ac61d4736f51a2b&pin=5555')
        .draft!;
    expect(draft.account.storedPin, isNull);
    expect(
      (draft.account.config as MotpConfig).pinPolicy,
      MotpPinPolicy.askEveryTime,
    );
    expect(draft.legacyMessage, isNotNull);
  });

  test('ambiguous duplicated URI parameters are rejected', () {
    expect(
      parser
          .parse('otpauth://totp/Example:user?secret=2FASTEST&secret=2FASTEST')
          .failure,
      isNotNull,
    );
  });

  EnrollmentDraft success(String uri, {bool confirmWeak = true}) {
    final result = parser.parse(uri);
    expect(result.failure, isNull, reason: uri);
    final draft = result.draft!;
    if (draft.requiresWeakConfirmation && !confirmWeak) {
      throw EnrollmentFailure(
        EnrollmentFailureKind.weakSecret,
        draft.secretStrength?.message ?? 'weak',
      );
    }
    return draft;
  }

  test('parses a standard TOTP URI', () {
    final draft = success(
      'otpauth://totp/GitHub:dev@example.com?secret=JBSWY3DPEHPK3PXP&issuer=GitHub',
    );
    expect(draft.account.issuer, 'GitHub');
    expect(draft.account.label, 'dev@example.com');
    final config = draft.account.config;
    expect(config, isA<TotpConfig>());
    expect((config as TotpConfig).digits, 6);
    expect(config.algorithm, HashAlgorithm.sha1);
  });

  test('flags the short 2FAS test secret as weak but importable', () {
    final result = parser.parse(
      'otpauth://totp/2FAS:Test%20token?secret=2FASTEST&issuer=2FAS',
    );
    expect(result.failure, isNull);
    expect(result.draft!.requiresWeakConfirmation, isTrue);
    expect(result.draft!.account.secret, '2FASTEST');
  });

  test('parses SHA-256 and 8-digit options', () {
    final draft = success(
      'otpauth://totp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example'
      '&algorithm=SHA256&digits=8&period=60',
    );
    final config = draft.account.config as TotpConfig;
    expect(config.algorithm, HashAlgorithm.sha256);
    expect(config.digits, 8);
    expect(config.periodSeconds, 60);
  });

  test('rejects non-otpauth URIs', () {
    expect(
      parser.parse('https://example.com').failure?.kind,
      EnrollmentFailureKind.unsupportedType,
    );
  });

  test('rejects malformed setup keys', () {
    expect(
      parser
          .parse(
            'otpauth://totp/Example:user?secret=NOT-BASE32&issuer=Example',
          )
          .failure
          ?.kind,
      EnrollmentFailureKind.malformedSecret,
    );
  });

  test('rejects unsafe periods and unsupported algorithms', () {
    expect(
      parser
          .parse(
            'otpauth://totp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example&period=0',
          )
          .failure
          ?.kind,
      EnrollmentFailureKind.unsupportedDigitsOrPeriod,
    );
    expect(
      parser
          .parse(
            'otpauth://totp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example&algorithm=MD5',
          )
          .failure
          ?.kind,
      EnrollmentFailureKind.unsupportedHash,
    );
  });

  test('parses HOTP with a counter', () {
    final draft = success(
      'otpauth://hotp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example&counter=7',
    );
    final config = draft.account.config as HotpConfig;
    expect(config.counter, 7);
  });

  test('rejects HOTP without a counter', () {
    expect(
      parser
          .parse(
            'otpauth://hotp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example',
          )
          .failure
          ?.kind,
      EnrollmentFailureKind.missingCounter,
    );
    expect(
      parser
          .parse(
            'otpauth://hotp/Example:user?secret=JBSWY3DPEHPK3PXP&issuer=Example&counter=-1',
          )
          .failure
          ?.kind,
      EnrollmentFailureKind.missingCounter,
    );
  });

  test('routes explicit Steam markers to Steam config', () {
    final draft = success(
      'otpauth://totp/Steam:user?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ'
      '&issuer=Steam&encoder=steam',
    );
    expect(draft.account.config, isA<SteamConfig>());
    // Stratum-style exports identify Steam through issuer alone.
    final plain = success(
      'otpauth://totp/Steam:user?secret=JBSWY3DPEHPK3PXP&issuer=Steam',
    );
    expect(plain.account.config, isA<SteamConfig>());
  });

  test('parses mOTP import URIs as legacy', () {
    final draft = success(
      'otpauth://motp/Example:user?secret=7ac61d4736f51a2b&issuer=Example&pin=5555',
    );
    expect(draft.account.config, isA<MotpConfig>());
    expect(draft.secretStrength?.isLegacy, isTrue);
  });

  test('parses legacy YAOTP payloads and validates PIN length', () {
    final draft = success(
      'otpauth://yaotp/user?secret=LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI&pin=7586',
    );
    final config = draft.account.config as YaotpConfig;
    expect(config.pinLength, 4);
    expect(
      parser
          .parse(
            'otpauth://yaotp/user?secret=LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI&pin=758600',
          )
          .failure
          ?.kind,
      EnrollmentFailureKind.invalidYaotp,
    );
    expect(
      parser
          .parse(
            'otpauth://yaotp/user?secret=JBSWY3DPEHPK3PXP&pin=7586',
          )
          .failure
          ?.kind,
      EnrollmentFailureKind.invalidYaotp,
    );
  });

  test('rejects oversized enrollment input', () {
    expect(
      parser.parse('otpauth://totp/x?secret=${'A' * 9000}').failure?.kind,
      EnrollmentFailureKind.malformedUri,
    );
  });
}
