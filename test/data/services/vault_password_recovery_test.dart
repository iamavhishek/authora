import 'dart:convert';

import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<TestAppHarness> brokenBiometricHarness() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final harness = TestAppHarness();
    await harness.initialize(deviceAuthenticationAvailable: true);
    addTearDown(harness.dispose);
    await harness.security.setupVaultPassword(() async => 'Vault123!');
    expect(await harness.security.switchToBiometrics(), isTrue);
    expect(
      jsonDecode(harness.settingsData[RememberedVaultPassword.recordKey]!),
      containsPair('mode', 'biometric'),
    );
    harness.rememberedData.clear();
    harness.guard.lock();
    return harness;
  }

  test(
    'lost protected record recovers with the vault password and repairs the record',
    () async {
      final harness = await brokenBiometricHarness();
      // The normal unlock cannot reach the password prompt any more.
      expect(
        await harness.security.unlockWithPassword(
          () async => throw StateError('Must not prompt'),
        ),
        isFalse,
      );
      expect(harness.guard.isUnlocked, isFalse);

      var requests = 0;
      expect(
        await harness.security.recoverWithPassword(() async {
          requests++;
          return 'Vault123!';
        }),
        isTrue,
      );
      expect(requests, 1);
      await harness.security.finalizeAccountUnlock();
      expect(harness.guard.isUnlocked, isTrue);
      expect(await harness.accounts.loadAccounts(), hasLength(1));
      expect(
        harness.rememberedData[RememberedVaultPassword.recordKey],
        'Vault123!',
      );
      expect(
        jsonDecode(harness.settingsData[RememberedVaultPassword.recordKey]!),
        containsPair('mode', 'biometric'),
      );
    },
  );

  test(
    'a wrong recovery password leaves the vault locked and the records intact',
    () async {
      final harness = await brokenBiometricHarness();
      final settingsBefore = Map.of(harness.settingsData);
      final rememberedBefore = Map.of(harness.rememberedData);
      expect(
        await harness.security.recoverWithPassword(() async => 'Wrong123!'),
        isFalse,
      );
      expect(harness.guard.isUnlocked, isFalse);
      expect(harness.settingsData, settingsBefore);
      expect(harness.rememberedData, rememberedBefore);
    },
  );

  test('cancelling the recovery password keeps the vault locked', () async {
    final harness = await brokenBiometricHarness();
    final rememberedBefore = Map.of(harness.rememberedData);
    expect(
      await harness.security.recoverWithPassword(() async => null),
      isFalse,
    );
    expect(harness.guard.isUnlocked, isFalse);
    expect(harness.rememberedData, rememberedBefore);
  });

  test(
    'the verified password still unlocks when the record cannot be re-saved',
    () async {
      final harness = await brokenBiometricHarness();
      harness.failRememberedWrites = true;
      expect(
        await harness.security.recoverWithPassword(() async => 'Vault123!'),
        isTrue,
      );
      await harness.security.finalizeAccountUnlock();
      expect(await harness.accounts.loadAccounts(), hasLength(1));
      // No half-written record may claim a protected biometric credential.
      expect(
        harness.settingsData.containsKey(RememberedVaultPassword.recordKey),
        isFalse,
      );
      expect(harness.rememberedData, isEmpty);
    },
  );
}
