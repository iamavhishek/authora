import 'package:auth_app/data/services/otp/yaotp_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// YAOTP vectors from the independently published KeeYaOtp test suite
/// (vectors are facts, reused here; the Dart engine is a clean-room
/// reimplementation — no implementation code copied).
void main() {
  const engine = YaotpEngine();

  test('raw key and validated full payload produce the same code', () {
    expect(
      engine.generate(
        base32Secret: 'LA2V6KMCGYMWWVEW64RNP3JA3I',
        pin: '7586',
        now: DateTime.fromMillisecondsSinceEpoch(1581064020000, isUtc: true),
      ),
      'oactmacq',
    );
  });

  DateTime utc(int y, int mo, int d, int h, int mi, int s) =>
      DateTime.utc(y, mo, d, h, mi, s);

  test('KeeYaOtp vectors', () {
    expect(
      engine.generate(
        base32Secret: 'LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI',
        pin: '7586',
        now: utc(2020, 02, 07, 08, 27, 00),
      ),
      'oactmacq',
    );
    expect(
      engine.generate(
        base32Secret: 'LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI',
        pin: '7586',
        now: utc(2020, 02, 07, 15, 53, 30),
      ),
      'wemdwrix',
    );
    expect(
      engine.generate(
        base32Secret: 'JBGSAU4G7IEZG6OY4UAXX62JU4AAAAAAHTSG4HXU3M',
        pin: '5210481216086702',
        now: utc(2020, 02, 07, 16, 04, 29),
      ),
      'dfrpywob',
    );
    expect(
      engine.generate(
        base32Secret: 'JBGSAU4G7IEZG6OY4UAXX62JU4AAAAAAHTSG4HXU3M',
        pin: '5210481216086702',
        now: utc(2020, 02, 07, 16, 30, 59),
      ),
      'vunyprpd',
    );
  });

  test('output is eight lowercase letters', () {
    final code = engine.generate(
      base32Secret: 'LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI',
      pin: '7586',
      now: utc(2020, 02, 07, 08, 27, 00),
    );
    expect(code, hasLength(8));
    expect(RegExp(r'^[a-z]{8}$').hasMatch(code), isTrue);
  });

  test('rejects bad CRC payloads', () {
    expect(
      () => engine.generate(
        base32Secret: 'JBSWY3DPEHPK3PXP',
        pin: '7586',
        now: utc(2020, 02, 07, 08, 27, 00),
      ),
      throwsFormatException,
    );
  });

  test('rejects PIN length mismatching the payload', () {
    // Payload embeds pin length 4; a 6-digit PIN must fail.
    expect(
      () => engine.generate(
        base32Secret: 'LA2V6KMCGYMWWVEW64RNP3JA3IAAAAAAHTSG4HRZPI',
        pin: '758600',
        now: utc(2020, 02, 07, 08, 27, 00),
      ),
      throwsFormatException,
    );
  });
}
