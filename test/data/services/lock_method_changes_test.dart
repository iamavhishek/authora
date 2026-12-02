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
    'switchToBiometrics with no PIN skips the separate OS prompt and writes once',
    () async {
      final harness = await androidHarness();

      expect(await harness.security.switchToBiometrics(), isTrue);

      verifyNoOsPrompt(harness);
      expect(
        harness.rememberedData[RememberedVaultPassword.recordKey],
        'Vault123!',
      );
      expect(
        jsonDecode(
          harness.settingsData[RememberedVaultPassword.recordKey]!,
        ),
        containsPair('store', RememberedVaultPassword.protectedStoreValue),
      );
    },
  );

  test('switchToBiometrics with a PIN still authenticates once', () async {
    final harness = await androidHarness(deviceAuthenticationAvailable: true);
    await harness.security.setAppPin('174829');
    var pinPrompts = 0;
    harness.security.setPinAuthentication(() async {
      pinPrompts++;
      return (await harness.security.verifyAppPin('174829')).verified;
    });

    expect(await harness.security.switchToBiometrics(), isTrue);

    expect(pinPrompts, 1);
    verifyNoOsPrompt(harness);
  });

  test(
    'enabling app lock with no PIN relies on the protected write',
    () async {
      final harness = await androidHarness();

      expect(await harness.security.authenticateAppLockChange(true), isTrue);

      verifyNoOsPrompt(harness);
    },
  );

  test(
    'a failed protected write leaves switchToBiometrics untouched',
    () async {
      final harness = await androidHarness();
      final settingsBefore = Map.of(harness.settingsData);
      final rememberedBefore = Map.of(harness.rememberedData);
      harness.failRememberedWrites = true;

      await expectLater(
        harness.security.switchToBiometrics(),
        throwsA(isA<StateError>()),
      );

      expect(harness.settingsData, settingsBefore);
      expect(harness.rememberedData, rememberedBefore);
      verifyNoOsPrompt(harness);
    },
  );

  test(
    'a failed protected write leaves setAppPin and the old PIN intact',
    () async {
      final harness = await androidHarness(deviceAuthenticationAvailable: true);
      await harness.security.setAppPin('111111');
      harness.security.setPinAuthentication(() async => true);
      expect(await harness.security.switchToBiometrics(), isTrue);
      final settingsBefore = Map.of(harness.settingsData);
      final rememberedBefore = Map.of(harness.rememberedData);
      harness.failRememberedWrites = true;

      await expectLater(
        harness.security.setAppPin('222222'),
        throwsA(isA<StateError>()),
      );

      expect(harness.settingsData, settingsBefore);
      expect(harness.rememberedData, rememberedBefore);
      expect((await harness.security.verifyAppPin('111111')).verified, isTrue);
      expect((await harness.security.verifyAppPin('222222')).verified, isFalse);
    },
  );

  test(
    'a failed protected write leaves removeAppPin and the old PIN intact',
    () async {
      final harness = await androidHarness(deviceAuthenticationAvailable: true);
      await harness.security.setAppPin('111111');
      harness.security.setPinAuthentication(() async => true);
      expect(await harness.security.switchToBiometrics(), isTrue);
      final settingsBefore = Map.of(harness.settingsData);
      final rememberedBefore = Map.of(harness.rememberedData);
      harness.failRememberedWrites = true;

      await expectLater(
        harness.security.removeAppPin(),
        throwsA(isA<StateError>()),
      );

      expect(harness.settingsData, settingsBefore);
      expect(harness.rememberedData, rememberedBefore);
      expect((await harness.security.verifyAppPin('111111')).verified, isTrue);
    },
  );

  test(
    'a failed protected write leaves app lock disabled',
    () async {
      final harness = await androidHarness();
      final settingsBefore = Map.of(harness.settingsData);
      final rememberedBefore = Map.of(harness.rememberedData);
      harness.failRememberedWrites = true;

      await expectLater(
        harness.security.setAppLockEnabled(true),
        throwsA(isA<StateError>()),
      );

      expect(harness.settingsData, settingsBefore);
      expect(harness.rememberedData, rememberedBefore);
    },
  );

  test(
    'removing the PIN with a screen lock keeps app lock on via the screen lock',
    () async {
      final harness = await androidHarness();
      await harness.security.setAppPin('111111');

      await harness.security.removeAppPin();

      expect(await harness.security.hasAppPin(), isFalse);
      final settings = await harness.security.loadSettings();
      expect(settings.appLockEnabled, isTrue);
      expect(settings.biometricUnlockEnabled, isTrue);
      // No software copy of the credential may outlive the PIN.
      final record = jsonDecode(
        harness.settingsData[RememberedVaultPassword.recordKey]!,
      ) as Map<String, dynamic>;
      expect(record.containsKey('password'), isFalse);
      expect(record.containsKey('pinFallback'), isFalse);
      expect(
        harness.settingsData.values.any(
          (v) => v?.contains('Vault123!') ?? false,
        ),
        isFalse,
      );
    },
  );

  test(
    'removing the PIN without a screen lock turns app lock off as before',
    () async {
      final harness = await androidHarness(secureScreenLock: false);
      await harness.security.setAppPin('111111');

      await harness.security.removeAppPin();

      expect(await harness.security.hasAppPin(), isFalse);
      expect((await harness.security.loadSettings()).appLockEnabled, isFalse);
    },
  );

  test(
    'onboarding retry asks for the password again when the vault is not ready',
    () async {
      final harness = await androidHarness();
      expect(await harness.security.isVaultReady(), isTrue);
      // A new session kept the password but lost the in-memory vault key.
      harness.store.clearVaultKey();
      harness.guard.unlock();
      expect(await harness.security.isVaultReady(), isFalse);

      var requests = 0;
      expect(
        await harness.security.setupVaultPassword(() async {
          requests++;
          return 'Vault123!';
        }),
        isTrue,
      );

      expect(requests, 1);
      expect(await harness.security.isVaultReady(), isTrue);
    },
  );

  test(
    'a cancelled protected write after saving the password does not fail setup',
    () async {
      final harness = await androidHarness(deviceAuthenticationAvailable: true);
      expect(await harness.security.switchToBiometrics(), isTrue);
      harness.store.clearVaultKey();
      harness.guard.unlock();
      harness.failRememberedWrites = true;

      var requests = 0;
      expect(
        await harness.security.setupVaultPassword(() async {
          requests++;
          return 'Vault123!';
        }),
        isTrue,
      );

      expect(requests, 1);
      expect(await harness.security.isVaultReady(), isTrue);
    },
  );
}
