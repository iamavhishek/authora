import 'dart:convert';

import 'package:auth_app/data/services/app_pin_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  late Map<String, String> data;
  late _Storage storage;
  late DateTime now;
  late AppPinService service;

  setUp(() {
    data = {};
    storage = _Storage();
    now = DateTime.utc(2026, 10, 10);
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
    service = AppPinService(storage, now: () => now);
  });

  test(
    'stores a salted verifier, checks the PIN and supports replacement',
    () async {
      expect(await service.isConfigured(), isFalse);
      await service.setPin('174829');
      final original = data[AppPinService.storageKey]!;
      final record = jsonDecode(original) as Map<String, dynamic>;
      expect(record.containsKey('pin'), isFalse);
      expect(base64Decode(record['hash'] as String), hasLength(32));
      expect(base64Decode(record['salt'] as String), hasLength(16));
      expect((await service.verify('174829')).verified, isTrue);
      expect((await service.verify('111111')).verified, isFalse);
      await service.setPin('628471');
      expect(data[AppPinService.storageKey], isNot(original));
      expect((await service.verify('174829')).verified, isFalse);
      expect((await service.verify('628471')).verified, isTrue);
      await service.remove();
      expect(await service.isConfigured(), isFalse);
      expect((await service.verify('628471')).verified, isFalse);
    },
  );

  test(
    'lockout survives recreation and cannot be bypassed with the correct PIN',
    () async {
      await service.setPin('174829');
      for (var attempt = 0; attempt < 4; attempt++) {
        expect((await service.verify('111111')).retryAfter, Duration.zero);
      }
      expect(
        (await service.verify('111111')).retryAfter,
        const Duration(seconds: 30),
      );
      service = AppPinService(storage, now: () => now);
      expect((await service.verify('174829')).verified, isFalse);
      expect(
        (await service.verify('174829')).retryAfter,
        const Duration(seconds: 30),
      );
      now = now.add(const Duration(seconds: 30));
      expect(
        (await service.verify('111111')).retryAfter,
        const Duration(seconds: 60),
      );
      now = now.add(const Duration(seconds: 60));
      expect((await service.verify('174829')).verified, isTrue);
      expect((await service.verify('111111')).retryAfter, Duration.zero);
    },
  );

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
      expect(jsonDecode(data[AppPinService.storageKey]!)['failures'], 5);
    },
  );
}
