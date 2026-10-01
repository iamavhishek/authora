import 'package:auth_app/data/services/otp/motp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// mOTP compatibility vectors, cross-checked against the python-mOTP
/// reference (`MD5HEX(counter || secret || pin)`, first 6 hex chars).
void main() {
  const engine = MotpEngine();

  test('longer ASCII mOTP secrets preserve case', () {
    final now = DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final code = engine.generate(
      initSecret: 'CaseSensitiveSecret123',
      pin: '5555',
      now: now,
    );
    expect(code, matches(RegExp(r'^[0-9a-f]{6}$')));
    expect(
      code,
      isNot(
        engine.generate(
          initSecret: 'casesensitivesecret123',
          pin: '5555',
          now: now,
        ),
      ),
    );
  });

  DateTime at(int unixSeconds) =>
      DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000, isUtc: true);

  test('reference vectors', () {
    expect(
      engine.generate(
        initSecret: '7ac61d4736f51a2b',
        pin: '5555',
        now: at(0),
      ),
      'c42a26',
    );
    expect(
      engine.generate(initSecret: '7ac61d4736f51a2b', pin: '5555', now: at(10)),
      'b2dbf5',
    );
    expect(
      engine.generate(initSecret: '7ac61d4736f51a2b', pin: '5555', now: at(59)),
      'eb1456',
    );
    expect(
      engine.generate(
        initSecret: 'abcdef0123456789',
        pin: '1234',
        now: at(1234567890),
      ),
      '6d9448',
    );
  });

  test('10-second steps: same code within a step', () {
    final a = engine.generate(
      initSecret: '7ac61d4736f51a2b',
      pin: '5555',
      now: at(1700000000),
    );
    final b = engine.generate(
      initSecret: '7ac61d4736f51a2b',
      pin: '5555',
      now: at(1700000009),
    );
    expect(a, b);
    expect(a, 'b2a0cd');
  });

  test('output is lowercase hex, leading zeroes preserved', () {
    final code = engine.generate(
      initSecret: '7ac61d4736f51a2b',
      pin: '5555',
      now: at(1234567890),
    );
    expect(code, '09cb10');
    expect(code, hasLength(6));
  });

  test('validates secret and PIN shapes', () {
    expect(
      () => engine.generate(
        initSecret: 'too-short',
        pin: '5555',
        now: at(0),
      ),
      throwsFormatException,
    );
    expect(
      () => engine.generate(
        initSecret: '7ac61d4736f51a2b',
        pin: '55',
        now: at(0),
      ),
      throwsFormatException,
    );
  });
}
