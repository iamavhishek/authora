import 'dart:convert';

import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/support/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'biometric-only lock can be disabled without configuring a PIN',
    () async {
      final harness = TestAppHarness();
      await harness.initialize(deviceAuthenticationAvailable: true);
      addTearDown(harness.dispose);
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      expect(await harness.security.switchToBiometrics(), isTrue);
      expect(await harness.security.disableBiometrics(), isTrue);
      final settings = await harness.security.loadSettings();
      expect(settings.biometricUnlockEnabled, isFalse);
      expect(settings.appPinEnabled, isFalse);
      expect(settings.appLockEnabled, isFalse);
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isTrue);
      await harness.security.finalizeAccountUnlock();
      expect(await harness.accounts.loadAccounts(), hasLength(1));
    },
  );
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
    'PIN verification gates secure-storage access and supports PIN changes',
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
        contains('Vault123!'),
      );
      harness.guard.lock();
      harness.security.setPinAuthentication(
        () async => (await harness.security.verifyAppPin('111111')).verified,
      );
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
  test(
    'both methods retain the PIN and support explicit PIN fallback',
    () async {
      final harness = TestAppHarness();
      await harness.initialize(deviceAuthenticationAvailable: true);
      addTearDown(harness.dispose);
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      await harness.security.setAppPin('174829');
      harness.security.setPinAuthentication(
        () async => (await harness.security.verifyAppPin('174829')).verified,
      );
      expect(await harness.security.switchToBiometrics(), isTrue);
      expect(await harness.security.hasAppPin(), isTrue);
      expect(
        (await harness.security.loadSettings()).biometricUnlockEnabled,
        isTrue,
      );
      harness.guard.lock();
      var pinRequests = 0;
      harness.security.setPinAuthentication(() async {
        pinRequests++;
        return (await harness.security.verifyAppPin('174829')).verified;
      });
      // PIN is chosen explicitly and does not require a biometric challenge.
      expect(await harness.security.unlockAccounts(usePin: true), isTrue);
      expect(pinRequests, 1);
      await harness.security.finalizeAccountUnlock();
      expect((await harness.accounts.loadAccounts()).length, 1);
      await harness.security.setAppLockEnabled(false);
      await harness.security.setAppLockEnabled(true);
      expect(
        (await harness.security.loadSettings()).biometricUnlockEnabled,
        isTrue,
      );
      expect(await harness.security.hasAppPin(), isTrue);
      await harness.security.disableBiometrics();
      expect(
        (await harness.security.loadSettings()).biometricUnlockEnabled,
        isFalse,
      );
      expect(await harness.security.hasAppPin(), isTrue);
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isTrue);
      expect(await harness.security.switchToBiometrics(), isTrue);
      await harness.security.removeAppPin();
      final settings = await harness.security.loadSettings();
      expect(settings.appPinEnabled, isFalse);
      expect(settings.appLockEnabled, isTrue);
      expect(settings.biometricUnlockEnabled, isTrue);
    },
  );

  test('no-lock device requires the vault password after setup', () async {
    final harness = TestAppHarness();
    await harness.initialize(secureScreenLock: false);
    addTearDown(harness.dispose);
    await harness.security.setupVaultPassword(() async => 'Vault123!');
    harness.guard.lock();
    expect(await harness.security.unlockAccounts(), isFalse);
    expect(
      await harness.security.unlockWithPassword(() async => 'Vault123!'),
      isTrue,
    );
    await harness.security.finalizeAccountUnlock();
    expect(await harness.accounts.loadAccounts(), hasLength(1));
  });

  test(
    'removing the app PIN on a no-lock device requires the vault password',
    () async {
      final harness = TestAppHarness();
      await harness.initialize(secureScreenLock: false);
      addTearDown(harness.dispose);
      await harness.security.setupVaultPassword(() async => 'Vault123!');
      await harness.security.setAppPin('174829');
      harness.security.setPinAuthentication(() async => true);
      await harness.security.removeAppPin();
      harness.guard.lock();
      expect(await harness.security.unlockAccounts(), isFalse);
      expect(
        await harness.security.unlockWithPassword(() async => 'Vault123!'),
        isTrue,
      );
      await harness.security.finalizeAccountUnlock();
      expect(await harness.accounts.loadAccounts(), hasLength(1));
    },
  );

  test('existing PIN-encrypted credentials migrate only after successful PIN and vault unlock', () async {
    final harness = TestAppHarness();
    await harness.initialize();
    addTearDown(harness.dispose);
    await harness.security.setupVaultPassword(() async => 'Vault123!');
    await harness.security.setAppPin('174829');
    final salt = List<int>.generate(16, (i) => i);
    final key = await Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 600000,
      bits: 256,
    ).deriveKeyFromPassword(password: '174829', nonce: salt);
    final box = await AesGcm.with256bits().encrypt(
      utf8.encode('Vault123!'),
      secretKey: key,
      nonce: List<int>.generate(12, (i) => i),
      aad: utf8.encode('tokn.remembered.pin.v2'),
    );
    key.destroy();
    final legacyRecord = jsonEncode({
      'mode': 'pin',
      'salt': base64Encode(salt),
      'nonce': base64Encode(box.nonce),
      'ciphertext': base64Encode(box.cipherText),
      'mac': base64Encode(box.mac.bytes),
    });
    harness.settingsData[RememberedVaultPassword.recordKey] = legacyRecord;
    harness.guard.lock();
    harness.security.setPinAuthentication(
      () async => (await harness.security.verifyAppPin('111111')).verified,
    );
    expect(await harness.security.unlockAccounts(), isFalse);
    expect(
      harness.settingsData[RememberedVaultPassword.recordKey],
      legacyRecord,
    );
    harness.security.setPinAuthentication(
      () async => (await harness.security.verifyAppPin('174829')).verified,
    );
    expect(await harness.security.unlockAccounts(), isTrue);
    expect(
      jsonDecode(harness.settingsData[RememberedVaultPassword.recordKey]!),
      {'mode': 'pin', 'password': 'Vault123!'},
    );
    await harness.security.finalizeAccountUnlock();
    expect((await harness.accounts.loadAccounts()).length, 1);
    harness.guard.lock();
    expect(await harness.security.unlockAccounts(), isTrue);
  });
}
