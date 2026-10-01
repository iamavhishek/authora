import 'package:auth_app/data/services/otp/base32_codec.dart';
import 'package:auth_app/data/services/otp/hotp_engine.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:flutter_test/flutter_test.dart';

/// RFC 4226 Appendix D vectors.
/// Secret is ASCII "12345678901234567890" (20 bytes).
/// Base32 of that ASCII: GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ
void main() {
  const engine = HotpEngine();
  const base32Secret = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';

  // Sanity: the Base32 fixture really is the RFC ASCII secret.
  test('fixture secret matches RFC 4226 ASCII key', () {
    expect(
      String.fromCharCodes(Base32Codec.decode(base32Secret)),
      '12345678901234567890',
    );
  });

  group('RFC 4226 counters 0-9 (SHA-1, 6 digits)', () {
    const expected = [
      '755224',
      '287082',
      '359152',
      '969429',
      '338314',
      '254676',
      '287922',
      '162583',
      '399871',
      '520489',
    ];
    for (var counter = 0; counter < expected.length; counter++) {
      test('counter $counter -> ${expected[counter]}', () {
        expect(
          engine.generateWithBase32(
            secret: base32Secret,
            counter: counter,
            algorithm: HashAlgorithm.sha1,
            digits: 6,
          ),
          expected[counter],
        );
      });
    }
  });

  test('counter is big-endian (counter 1 != byte-reversed)', () {
    final forward = engine.generateWithBase32(
      secret: base32Secret,
      counter: 1,
      algorithm: HashAlgorithm.sha1,
      digits: 6,
    );
    expect(forward, '287082');
  });

  test('rejects negative and overflowing counters', () {
    expect(
      () => engine.generateWithBase32(
        secret: base32Secret,
        counter: -1,
        algorithm: HashAlgorithm.sha1,
        digits: 6,
      ),
      throwsFormatException,
    );
    expect(
      () => engine.generateWithBase32(
        secret: base32Secret,
        counter: 0x8000000000000000,
        algorithm: HashAlgorithm.sha1,
        digits: 6,
      ),
      throwsFormatException,
    );
  });

  test('SHA-256/SHA-512 extension vectors (independent implementation)', () {
    // Ecosystem extensions beyond the RFC 4226 SHA-1 profile, cross-checked
    // against Python hmac with the same ASCII key.
    String hotp(int counter, HashAlgorithm algorithm, int digits) =>
        engine.generateWithBase32(
          secret: base32Secret,
          counter: counter,
          algorithm: algorithm,
          digits: digits,
        );
    expect(hotp(0, HashAlgorithm.sha256, 6), '875740');
    expect(hotp(1, HashAlgorithm.sha256, 6), '247374');
    expect(hotp(9, HashAlgorithm.sha256, 6), '184989');
    expect(hotp(0, HashAlgorithm.sha512, 6), '125165');
    expect(hotp(1, HashAlgorithm.sha512, 6), '342147');
    expect(hotp(9, HashAlgorithm.sha512, 6), '643409');
    // 8-digit SHA-1 shares the low 6 digits with the RFC vector (755224).
    expect(hotp(0, HashAlgorithm.sha1, 8), '84755224');
  });
}
