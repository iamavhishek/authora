import 'dart:async';

import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Service extends Mock implements SecurityService {}

SecuritySettingsSnapshot _snapshot({bool hideCodes = false}) =>
    SecuritySettingsSnapshot(
      appLockEnabled: false,
      vaultPasswordEnabled: false,
      biometricUnlockEnabled: false,
      appPinEnabled: false,
      screenPrivacyEnabled: true,
      hideCodes: hideCodes,
      showNextCode: false,
      copyWhenHiddenEnabled: false,
      tapToCopyEnabled: false,
      onlineIconsEnabled: false,
      showAccountName: true,
      accountSort: 'oldest',
      gridViewEnabled: false,
      themeMode: 'system',
      accentColor: 'emerald',
      deviceAccent: null,
      onboardingComplete: true,
      localeCode: 'system',
    );

/// Makes every [SecurityService.loadCriticalSettings] call return a future the
/// test completes by hand, and records them in call order.
List<Completer<SecuritySettingsSnapshot>> _controlLoads(_Service service) {
  final loads = <Completer<SecuritySettingsSnapshot>>[];
  when(service.loadCriticalSettings).thenAnswer((_) {
    final completer = Completer<SecuritySettingsSnapshot>();
    loads.add(completer);
    return completer.future;
  });
  return loads;
}

void main() {
  test('concurrent cold-start loads share one storage read', () async {
    final service = _Service();
    final loads = _controlLoads(service);
    final repository = SecurityRepository(service);

    final first = repository.loadSettings();
    final second = repository.loadSettings();
    expect(loads, hasLength(1));
    loads.single.complete(_snapshot());
    final results = await Future.wait([first, second]);
    expect(identical(results.first, results.last), isTrue);
    verify(service.loadCriticalSettings).called(1);
  });

  test('a write between loads forces a fresh storage read', () async {
    final service = _Service();
    final loads = _controlLoads(service);
    when(() => service.setCodesHidden(any())).thenAnswer((_) async {});
    final repository = SecurityRepository(service);

    final before = repository.loadSettings();
    expect(loads, hasLength(1));

    await repository.setCodesHidden(true);

    final after = repository.loadSettings();
    expect(
      loads,
      hasLength(2),
      reason: 'a caller that starts after a write cannot join the old read',
    );
    loads[0].complete(_snapshot());
    loads[1].complete(_snapshot(hideCodes: true));

    expect((await before).hideCodes, isFalse);
    expect((await after).hideCodes, isTrue);
  });

  test('a failed write still prevents joining the in-flight read', () async {
    final service = _Service();
    final loads = _controlLoads(service);
    when(() => service.setCodesHidden(any()))
        .thenThrow(StateError('write failed'));
    final repository = SecurityRepository(service);

    repository.loadSettings();
    expect(loads, hasLength(1));

    await expectLater(
      repository.setCodesHidden(true),
      throwsA(isA<StateError>()),
    );

    repository.loadSettings();
    expect(loads, hasLength(2));
    for (final load in loads) {
      load.complete(_snapshot());
    }
    await pumpEventQueue();
  });
}
