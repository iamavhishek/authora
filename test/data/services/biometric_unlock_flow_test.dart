import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'service saves opt-in only after decryption and restores access on restart',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final harness = TestAppHarness();
      await harness.initialize(deviceAuthenticationAvailable: true);
      addTearDown(harness.dispose);
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      await harness.security.setAppLockEnabled(true);
      expect(
        (await harness.security.loadSettings()).biometricUnlockEnabled,
        isFalse,
      );
      await expectLater(
        harness.security.setBiometricUnlock(true, password: 'Wrong123!'),
        throwsFormatException,
      );
      expect(harness.settingsData['tokn.biometric_unlock.enabled'], isNull);
      await harness.security.setBiometricUnlock(true, password: 'Vault123!');
      expect(
        (await harness.security.loadSettings()).biometricUnlockEnabled,
        isTrue,
      );
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isTrue);
      harness.guard.unlock();
      expect((await harness.accounts.loadAccounts()).length, 1);
      await harness.security.setBiometricUnlock(false);
      expect(
        (await harness.security.loadSettings()).biometricUnlockEnabled,
        isFalse,
      );
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isFalse);
    },
  );
}
