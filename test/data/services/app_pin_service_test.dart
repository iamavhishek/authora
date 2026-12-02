import 'dart:convert';

import 'package:authora/data/services/app_pin_service.dart';
import 'package:authora/data/services/password_key_derivation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

Future<String> _legacyHash(String pin, List<int> salt) async {
  final key = await PasswordKeyDerivation.derive(pin, salt, 100000);
  try {
    return base64Encode(await key.extractBytes());
  } finally {
    key.destroy();
  }
}

void main() {
  late Map<String, String> data;
  late _Storage storage;
  late DateTime now;
  late Duration elapsed;
  late AppPinService service;

  void advance(Duration duration) {
    now = now.add(duration);
    elapsed += duration;
  }

  setUp(() {
    data = {};
    storage = _Storage();
    now = DateTime.utc(2026, 10, 10);
    elapsed = Duration.zero;
    when(() => storage.read(key: any(named: 'key')))
        .thenAnswer((call) async => data[call.namedArguments[#key]]);
    when(
      () => storage.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      data[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    when(() => storage.delete(key: any(named: 'key'))).thenAnswer((call) async {
      data.remove(call.namedArguments[#key]);
    });
    service = AppPinService(
      storage,
      now: () => now,
      monotonic: () => elapsed,
    );
  });

  Map<String, dynamic> record() =>
      jsonDecode(data[AppPinService.storageKey]!) as Map<String, dynamic>;

  test('stores only a salted hash and verifies it', () async {
    await service.setPin('174829');
    final stored = record();
    expect(stored['pin'], isNull);
    expect(stored['hash'], isA<String>());
    expect(stored['salt'], isA<String>());
    expect(stored['iterations'], AppPinService.iterations);
    expect(stored['failures'], 0);
    expect(stored['blockedUntil'], 0);
    expect(stored['blockedFor'], 0);
    expect(base64Decode(stored['salt'] as String), hasLength(16));
    expect(data[AppPinService.storageKey]!, isNot(contains('174829')));

    expect((await service.verify('174829')).verified, isTrue);
    expect(data[AppPinService.storageKey]!, isNot(contains('174829')));
    expect((await service.verify('111111')).verified, isFalse);

    await service.remove();
    expect(await service.isConfigured(), isFalse);
    expect((await service.verify('174829')).verified, isFalse);
  });

  test('the new hashed format verifies and rejects a wrong PIN', () async {
    await service.setPin('174829');
    expect((await service.verify('174829')).verified, isTrue);
    expect((await service.verify('111111')).verified, isFalse);
  });

  test(
    'the old hash+salt format (no iterations) verifies and rejects',
    () async {
      final salt = List<int>.generate(16, (index) => index);
      data[AppPinService.storageKey] = jsonEncode({
        'hash': await _legacyHash('174829', salt),
        'salt': base64Encode(salt),
        'failures': 0,
        'blockedUntil': 0,
      });
      expect((await service.verify('111111')).verified, isFalse);
      expect((await service.verify('174829')).verified, isTrue);
    },
  );

  test(
    'a plaintext PIN verifies, rejects, and is upgraded on success',
    () async {
      data[AppPinService.storageKey] = jsonEncode({
        'pin': '174829',
        'failures': 0,
        'blockedUntil': 0,
      });
      expect((await service.verify('111111')).verified, isFalse);
      expect(record()['pin'], '174829');
      expect((await service.verify('174829')).verified, isTrue);
      final migrated = record();
      expect(migrated.containsKey('pin'), isFalse);
      expect(migrated['hash'], isA<String>());
      expect(migrated['salt'], isA<String>());
      expect(migrated['iterations'], AppPinService.iterations);
      expect(data[AppPinService.storageKey]!, isNot(contains('174829')));
    },
  );

  test(
    'migratePlaintext hashes a plain record and keeps lockout state',
    () async {
      data[AppPinService.storageKey] = jsonEncode({
        'pin': '174829',
        'failures': 6,
        'blockedUntil': 123456,
        'blockedFor': 60000,
      });
      await service.migratePlaintext();
      final migrated = record();
      expect(migrated.containsKey('pin'), isFalse);
      expect(migrated['hash'], isA<String>());
      expect(migrated['salt'], isA<String>());
      expect(migrated['iterations'], AppPinService.iterations);
      expect(migrated['failures'], 6);
      expect(migrated['blockedUntil'], 123456);
      expect(migrated['blockedFor'], 60000);
      expect(data[AppPinService.storageKey]!, isNot(contains('174829')));
      expect((await service.verify('174829')).verified, isTrue);
    },
  );

  test('migratePlaintext is a no-op for absent and hashed records', () async {
    await service.migratePlaintext();
    expect(data, isEmpty);

    await service.setPin('174829');
    final before = data[AppPinService.storageKey];
    await service.migratePlaintext();
    expect(data[AppPinService.storageKey], before);
  });

  test('lockout follows the consecutive-failure schedule', () async {
    await service.setPin('174829');
    const expected = [
      Duration.zero,
      Duration.zero,
      Duration.zero,
      Duration.zero,
      Duration(seconds: 30),
      Duration(seconds: 60),
      Duration(minutes: 2),
      Duration(minutes: 5),
      Duration(minutes: 15),
      Duration(hours: 1),
      Duration(hours: 1),
    ];
    for (var index = 0; index < expected.length; index++) {
      final result = await service.verify('111111');
      expect(
        result.retryAfter,
        expected[index],
        reason: 'failure ${index + 1}',
      );
      advance(result.retryAfter);
    }
    expect(record()['failures'], expected.length);
  });

  test('lockout survives recreation and blocks the correct PIN', () async {
    await service.setPin('174829');
    for (var attempt = 0; attempt < 4; attempt++) {
      expect((await service.verify('111111')).retryAfter, Duration.zero);
    }
    expect(
      (await service.verify('111111')).retryAfter,
      const Duration(seconds: 30),
    );
    service = AppPinService(
      storage,
      now: () => now,
      monotonic: () => elapsed,
    );
    final blocked = await service.verify('174829');
    expect(blocked.verified, isFalse);
    expect(blocked.retryAfter, const Duration(seconds: 30));
    advance(const Duration(seconds: 30));
    expect(
      (await service.verify('111111')).retryAfter,
      const Duration(seconds: 60),
    );
    advance(const Duration(seconds: 60));
    expect((await service.verify('174829')).verified, isTrue);
    expect((await service.verify('111111')).retryAfter, Duration.zero);
  });

  test('records without blockedFor still enforce their deadline', () async {
    await service.setPin('174829');
    final stored = record()
      ..remove('blockedFor')
      ..['blockedUntil'] = now
          .add(const Duration(seconds: 45))
          .millisecondsSinceEpoch;
    data[AppPinService.storageKey] = jsonEncode(stored);
    expect(await service.lockRemaining(), const Duration(seconds: 45));
    expect((await service.verify('174829')).verified, isFalse);
  });

  test('moving the clock backwards does not extend the lock', () async {
    await service.setPin('174829');
    for (var attempt = 0; attempt < 5; attempt++) {
      await service.verify('111111');
    }
    // Rewind the wall clock by ten minutes without touching the monotonic
    // source.
    now = now.subtract(const Duration(minutes: 10));
    final remaining = await service.lockRemaining();
    expect(remaining, const Duration(seconds: 30));
    expect(remaining, lessThanOrEqualTo(const Duration(seconds: 30)));
    expect(
      record()['blockedUntil'],
      now.millisecondsSinceEpoch + 30000,
    );
    final result = await service.verify('174829');
    expect(result.verified, isFalse);
    expect(result.retryAfter, lessThanOrEqualTo(const Duration(seconds: 30)));
  });

  test(
    'moving the clock forward within one instance does not skip the lock',
    () async {
      await service.setPin('174829');
      for (var attempt = 0; attempt < 5; attempt++) {
        await service.verify('111111');
      }
      // Jump two hours ahead without advancing the monotonic source.
      now = now.add(const Duration(hours: 2));
      final remaining = await service.lockRemaining();
      expect(remaining, greaterThan(Duration.zero));
      expect(remaining, lessThanOrEqualTo(const Duration(seconds: 30)));
      final result = await service.verify('174829');
      expect(result.verified, isFalse);
      expect(result.retryAfter, greaterThan(Duration.zero));
    },
  );

  test('lockRemaining counts no failure', () async {
    expect(await service.lockRemaining(), Duration.zero);
    await service.setPin('174829');
    expect(await service.lockRemaining(), Duration.zero);
    expect(record()['failures'], 0);
    await service.verify('111111');
    expect(await service.lockRemaining(), Duration.zero);
    expect(record()['failures'], 1);
    await service.lockRemaining();
    await service.lockRemaining();
    expect(record()['failures'], 1);
  });

  test('invalid PIN setup never writes a credential', () async {
    for (final pin in ['12345', '1234567', 'abcdef', '123 45']) {
      await expectLater(service.setPin(pin), throwsFormatException);
    }
    expect(data, isEmpty);
  });

  test(
    'simultaneous incorrect guesses still enforce the fifth-attempt lockout',
    () async {
      await service.setPin('174829');
      final results = await Future.wait(
        List.generate(6, (_) => service.verify('111111')),
      );
      expect(results[4].retryAfter, const Duration(seconds: 30));
      expect(results[5].retryAfter, const Duration(seconds: 30));
      expect(record()['failures'], 5);
    },
  );
}
