import 'dart:convert';

import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../integration_test/support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<TestAppHarness> androidHarness({
    bool deviceAuthenticationAvailable = false,
    bool secureScreenLock = true,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final harness = TestAppHarness();
    await harness.initialize(
      deviceAuthenticationAvailable: deviceAuthenticationAvailable,
      secureScreenLock: secureScreenLock,
    );
    addTearDown(harness.dispose);
    await harness.security.setupVaultPassword(() async => 'Vault123!');
    return harness;
  }

  void verifyNoOsPrompt(TestAppHarness harness) {
    verifyNever(
      () => harness.deviceAuthentication.authenticate(
        localizedReason: any(named: 'localizedReason'),
        persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
        biometricOnly: any(named: 'biometricOnly'),
      ),
    );
  }

  test(
    'enabling screen-lock app lock writes the protected credential',
    () async {
      final harness = await androidHarness();

      await harness.security.setAppLockEnabled(true);

      final settings = await harness.security.loadSettings();
      expect(settings.appLockEnabled, isTrue);
      expect(settings.biometricUnlockEnabled, isTrue);
      expect(
        jsonDecode(harness.settingsData[RememberedVaultPassword.recordKey]!),
        containsPair('mode', 'biometric'),
      );
      expect(harness.rememberedData, isNotEmpty);
      verifyNoOsPrompt(harness);
    },
  );

  test('disabling app lock clears the reusable credential', () async {
    final harness = await androidHarness();
    await harness.security.setAppLockEnabled(true);

    await harness.security.setAppLockEnabled(false);

    final settings = await harness.security.loadSettings();
    expect(settings.appLockEnabled, isFalse);
    expect(settings.biometricUnlockEnabled, isFalse);
    expect(
      harness.settingsData[RememberedVaultPassword.recordKey],
      isNull,
    );
  });

  test('a failed protected write leaves app lock disabled', () async {
    final harness = await androidHarness();
    harness.failRememberedWrites = true;

    await expectLater(
      harness.security.setAppLockEnabled(true),
      throwsA(isA<StateError>()),
    );

    final settings = await harness.security.loadSettings();
    expect(settings.appLockEnabled, isFalse);
  });

  test('switchToBiometrics requires a device lock', () async {
    final harness = await androidHarness(secureScreenLock: false);
    expect(await harness.security.switchToBiometrics(), isFalse);
    expect(await harness.security.isAppLockEnabled(), isFalse);
  });

  test('disabling biometrics turns app lock off', () async {
    final harness = await androidHarness();
    expect(await harness.security.switchToBiometrics(), isTrue);
    expect(await harness.security.isAppLockEnabled(), isTrue);

    expect(await harness.security.disableBiometrics(), isTrue);

    final settings = await harness.security.loadSettings();
    expect(settings.appLockEnabled, isFalse);
    expect(settings.biometricUnlockEnabled, isFalse);
    expect(
      harness.settingsData[RememberedVaultPassword.recordKey],
      isNull,
    );
  });

  test('losing the phone screen lock turns app lock off', () async {
    final harness = await androidHarness();
    expect(await harness.security.switchToBiometrics(), isTrue);

    when(
      harness.deviceAuthentication.isDeviceSupported,
    ).thenAnswer((_) async => false);

    final settings = await harness.security.loadSettings();
    expect(settings.appLockEnabled, isFalse);
    expect(settings.biometricUnlockEnabled, isFalse);
    expect(await harness.security.isBiometricUnlockEnabled(), isFalse);
  });
}
