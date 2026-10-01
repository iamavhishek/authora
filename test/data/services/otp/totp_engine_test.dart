import 'dart:typed_data';

import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:auth_app/data/services/otp/totp_engine.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:flutter_test/flutter_test.dart';

/// RFC 6238 Appendix B vectors (8 digits, T0 = 0, period 30).
/// Secrets are the ASCII strings from the RFC, Base32-encoded here.
void main() {
  const engine = TotpEngine();

  String sha1Secret() => Base32Codec.encode(_ascii('12345678901234567890'));
  String sha256Secret() => Base32Codec.encode(
    _ascii('12345678901234567890123456789012'),
  );
  String sha512Secret() => Base32Codec.encode(
    _ascii(
      '12345678901234567890123456789012'
      '34567890123456789012345678901234',
    ),
  );

  DateTime at(int unixSeconds) =>
      DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000, isUtc: true);

  group('RFC 6238 8-digit vectors', () {
    final cases = [
      (59, '94287082', '46119246', '90693936'),
      // Note: RFC 6238 has a known errata; SHA-512 at 1111111109 is 25091201.
      (1111111109, '07081804', '68084774', '25091201'),
      (1111111111, '14050471', '67062674', '99943326'),
      (1234567890, '89005924', '91819424', '93441116'),
      (2000000000, '69279037', '90698825', '38618901'),
      (20000000000, '65353130', '77737706', '47863826'),
    ];
    for (final (unix, sha1, sha256, sha512) in cases) {
      test('t=$unix', () {
        expect(
          engine.generate(
            base32Secret: sha1Secret(),
            now: at(unix),
            algorithm: HashAlgorithm.sha1,
            digits: 8,
            periodSeconds: 30,
          ),
          sha1,
        );
        expect(
          engine.generate(
            base32Secret: sha256Secret(),
            now: at(unix),
            algorithm: HashAlgorithm.sha256,
            digits: 8,
            periodSeconds: 30,
          ),
          sha256,
        );
        expect(
          engine.generate(
            base32Secret: sha512Secret(),
            now: at(unix),
            algorithm: HashAlgorithm.sha512,
            digits: 8,
            periodSeconds: 30,
          ),
          sha512,
        );
      });
    }
  });

  test('6-digit output matches RFC truncation', () {
    // 94287082 mod 10^6 = 287082.
    expect(
      engine.generate(
        base32Secret: sha1Secret(),
        now: at(59),
        algorithm: HashAlgorithm.sha1,
        digits: 6,
        periodSeconds: 30,
      ),
      '287082',
    );
  });

  test('rollover boundary: last second vs first second', () {
    final before = engine.generate(
      base32Secret: sha1Secret(),
      now: at(29),
      algorithm: HashAlgorithm.sha1,
      digits: 8,
      periodSeconds: 30,
    );
    final after = engine.generate(
      base32Secret: sha1Secret(),
      now: at(30),
      algorithm: HashAlgorithm.sha1,
      digits: 8,
      periodSeconds: 30,
    );
    expect(before, isNot(after));
    expect(
      engine.generate(
        base32Secret: sha1Secret(),
        now: at(59),
        algorithm: HashAlgorithm.sha1,
        digits: 8,
        periodSeconds: 30,
      ),
      after,
    );
  });

  test('non-default period shifts the counter', () {
    final a = engine.generate(
      base32Secret: sha1Secret(),
      now: at(60),
      algorithm: HashAlgorithm.sha1,
      digits: 6,
      periodSeconds: 60,
    );
    final b = engine.generate(
      base32Secret: sha1Secret(),
      now: at(119),
      algorithm: HashAlgorithm.sha1,
      digits: 6,
      periodSeconds: 60,
    );
    expect(a, b);
  });
}

Uint8List _ascii(String value) => Uint8List.fromList(value.codeUnits);
