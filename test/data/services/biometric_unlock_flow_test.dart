import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../integration_test/support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<TestAppHarness> harness({
    bool deviceAuthenticationAvailable = false,
    bool secureScreenLock = true,
  }) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final app = TestAppHarness();
    await app.initialize(
      deviceAuthenticationAvailable: deviceAuthenticationAvailable,
      secureScreenLock: secureScreenLock,
    );
    addTearDown(app.dispose);
    await app.security.setupVaultPassword(() async => 'Vault123!');
    return app;
  }

  test('app lock off requires the vault password to unlock', () async {
    final app = await harness();
    app.guard.lock();

    expect(await app.security.unlockAccounts(), isFalse);
    var prompts = 0;
    expect(
      await app.security.unlockWithPassword(() async {
        prompts++;
        return 'Vault123!';
      }),
      isTrue,
    );
    expect(prompts, 1);
    await app.security.finalizeAccountUnlock();
    expect(await app.accounts.loadAccounts(), hasLength(1));
  });

  test(
    'a screen-lock-only phone authenticates with device credentials',
    () async {
      final app = await harness(deviceAuthenticationAvailable: true);
      expect(await app.security.switchToBiometrics(), isTrue);

      expect(await app.security.authenticate(), isTrue);
      verify(
        () => app.deviceAuthentication.authenticate(
          localizedReason: any(named: 'localizedReason'),
          persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
          biometricOnly: any(named: 'biometricOnly', that: isFalse),
        ),
      ).called(1);
    },
  );

  test('a failed OS prompt never falls back to the vault password', () async {
    final app = await harness(deviceAuthenticationAvailable: true);
    expect(await app.security.switchToBiometrics(), isTrue);
    app.denyDeviceAuthentication = true;
    var prompts = 0;
    app.security.setPasswordConfirmation(() async {
      prompts++;
      return true;
    });

    expect(await app.security.authenticate(), isFalse);
    expect(prompts, 0);
  });

  test('the protected biometric credential unlocks the vault', () async {
    final app = await harness(deviceAuthenticationAvailable: true);
    expect(await app.security.switchToBiometrics(), isTrue);
    app.guard.lock();

    expect(await app.security.unlockAccounts(), isTrue);
    await app.security.finalizeAccountUnlock();
    expect(await app.accounts.loadAccounts(), hasLength(1));
  });
}
