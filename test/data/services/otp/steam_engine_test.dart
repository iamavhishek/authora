import 'dart:convert';

import 'package:auth_app/data/services/otp/steam_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// Steam Guard offline-code regression vectors.
///
/// The algorithm (HMAC-SHA1, 30s step, 5 chars over
/// `23456789BCDFGHJKMNPQRTVWXY`) is clean-room reimplemented from the
/// documented construction; the vectors below lock the implementation
/// against an independent Python reference using the same construction.
/// Key is Base64 of ASCII "12345678901234567890".
void main() {
  const engine = SteamEngine();
  final key = base64.encode('12345678901234567890'.codeUnits);

  DateTime at(int unixSeconds) =>
      DateTime.fromMillisecondsSinceEpoch(unixSeconds * 1000, isUtc: true);

  test('output is five chars from the Steam alphabet', () {
    final code = engine.generate(sharedSecret: key, now: at(1234567890));
    expect(code, hasLength(5));
    for (final unit in code.codeUnits) {
      expect(
        SteamEngine.alphabet.contains(String.fromCharCode(unit)),
        isTrue,
      );
    }
  });

  test('regression vectors (independent Python reference)', () {
    expect(engine.generate(sharedSecret: key, now: at(0)), 'GG5F5');
    expect(engine.generate(sharedSecret: key, now: at(30)), 'PV9M4');
    expect(engine.generate(sharedSecret: key, now: at(59)), 'PV9M4');
    expect(engine.generate(sharedSecret: key, now: at(1111111109)), 'PY4YB');
    expect(engine.generate(sharedSecret: key, now: at(1234567890)), 'VHHQY');
    expect(engine.generate(sharedSecret: key, now: at(2000000000)), '9N776');
  });

  test('rollover boundary changes the code', () {
    expect(
      engine.generate(sharedSecret: key, now: at(29)),
      isNot(engine.generate(sharedSecret: key, now: at(30))),
    );
  });

  test('rejects empty secrets', () {
    expect(
      () => engine.generate(sharedSecret: '  ', now: at(0)),
      throwsFormatException,
    );
  });
}
