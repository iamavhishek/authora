import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'password creation saves local unlock credentials and restores access',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final harness = TestAppHarness();
      await harness.initialize(deviceAuthenticationAvailable: true);
      addTearDown(harness.dispose);
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      expect(harness.keyData.values.single, contains('deviceUnlock'));
      expect(harness.keyData.values.single, isNot(contains('Vault123!')));
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isTrue);
      harness.guard.unlock();
      await harness.security.setAppLockEnabled(true);
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isTrue);
      harness.guard.unlock();
      expect((await harness.accounts.loadAccounts()).length, 1);
      await harness.security.setAppLockEnabled(false);
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isTrue);
    },
  );
}
