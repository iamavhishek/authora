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
      expect(harness.settingsData['tokn.vault_password.v1'], 'Vault123!');
      final accounts = Map.of(harness.accountData);
      final keys = Map.of(harness.keyData);
      expect(keys.values.single, isNot(contains('deviceUnlock')));
      for (final enabled in [true, false]) {
        await harness.security.setAppLockEnabled(enabled);
        expect(harness.accountData, accounts);
        expect(harness.keyData, keys);
        harness.guard.lock();
        expect(await harness.security.unlockAccounts(), isTrue);
        await harness.security.finalizeAccountUnlock();
        expect((await harness.accounts.loadAccounts()).length, 1);
        expect(harness.accountData, accounts);
        expect(harness.keyData, keys);
      }
    },
  );
}
