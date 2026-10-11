import 'dart:convert';

import 'package:auth_app/data/services/remembered_vault_password.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'app lock toggles leave password encryption and key storage untouched',
    () async {
      final harness = TestAppHarness();
      await harness.initialize(deviceAuthenticationAvailable: true);
      addTearDown(harness.dispose);
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      expect(
        harness.settingsData.containsKey(RememberedVaultPassword.legacyKey),
        isFalse,
      );
      expect(
        jsonDecode(
          harness.settingsData[RememberedVaultPassword.recordKey]!,
        )['mode'],
        'device',
      );
      final accounts = Map.of(harness.accountData);
      final keys = Map.of(harness.keyData);
      expect(keys.values.single, isNot(contains('deviceUnlock')));
      for (final enabled in [true, false]) {
        await harness.security.setAppLockEnabled(enabled);
        expect(harness.accountData, accounts);
        expect(harness.keyData, keys);
        harness.guard.lock();
        expect(
          await harness.security.unlockWithPassword(() async => 'Vault123!'),
          isTrue,
        );
        final record = harness.settingsData[RememberedVaultPassword.recordKey]!;
        expect(jsonDecode(record)['mode'], enabled ? 'biometric' : 'device');
        if (enabled) expect(record, isNot(contains('Vault123!')));
        await harness.security.finalizeAccountUnlock();
        expect((await harness.accounts.loadAccounts()).length, 1);
        expect(harness.accountData, accounts);
        expect(harness.keyData, keys);
      }
    },
  );
  test(
    'a forged PIN success cannot unwrap the remembered vault password',
    () async {
      final harness = TestAppHarness();
      await harness.initialize();
      addTearDown(harness.dispose);
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      await harness.security.setAppPin('174829');
      expect(
        harness.settingsData.containsKey(RememberedVaultPassword.legacyKey),
        isFalse,
      );
      expect(
        harness.settingsData[RememberedVaultPassword.recordKey],
        isNot(contains('Vault123!')),
      );
      harness.guard.lock();
      harness.security.setPinAuthentication(() async => true);
      expect(await harness.security.unlockAccounts(), isFalse);
      expect(harness.guard.isUnlocked, isFalse);
      harness.security.setPinAuthentication(
        () async => (await harness.security.verifyAppPin('174829')).verified,
      );
      expect(await harness.security.unlockAccounts(), isTrue);
      await harness.security.finalizeAccountUnlock();
      expect((await harness.accounts.loadAccounts()).length, 1);
      await harness.security.setAppPin('284917');
      harness.guard.lock();
      harness.security.setPinAuthentication(
        () async => (await harness.security.verifyAppPin('174829')).verified,
      );
      expect(await harness.security.unlockAccounts(), isFalse);
      harness.security.setPinAuthentication(
        () async => (await harness.security.verifyAppPin('284917')).verified,
      );
      expect(await harness.security.unlockAccounts(), isTrue);
    },
  );
}
