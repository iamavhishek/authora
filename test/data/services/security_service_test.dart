import 'dart:convert';

import 'package:authora/data/services/remembered_vault_password.dart';
import 'package:authora/data/services/secure_account_store.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _LocalAuthentication extends Mock implements LocalAuthentication {}

class _SecureAccountStore extends Mock implements SecureAccountStore {}

class _Remembered extends Mock implements RememberedVaultPassword {}

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  late _LocalAuthentication auth;
  late _SecureAccountStore store;
  late SecurityService service;
  late _Storage settings;
  late _Remembered remembered;
  late Map<String, String> settingsValues;

  setUp(() {
    auth = _LocalAuthentication();
    when(auth.getAvailableBiometrics)
        .thenAnswer((_) async => [BiometricType.fingerprint]);
    when(auth.isDeviceSupported).thenAnswer((_) async => true);
    store = _SecureAccountStore();
    settings = _Storage();
    remembered = _Remembered();
    registerFallbackValue(RememberedUnlock.device);
    when(() => remembered.canRememberFor(any())).thenAnswer((_) async => true);
    when(() => remembered.read(any())).thenAnswer((_) async => null);
    when(remembered.hasRecord).thenAnswer((_) async => false);
    when(remembered.hasProtectedBiometricRecord).thenAnswer((_) async => false);
    when(() => remembered.writeAuthenticates()).thenAnswer((_) async => false);
    when(remembered.reset).thenAnswer((_) async {});
    when(remembered.clear).thenAnswer((_) async {});
    when(() => remembered.write(any(), any())).thenAnswer((_) async {});
    service = SecurityService(
      rememberedPassword: remembered,
      storage: settings,
      localAuthentication: auth,
      accountStore: store,
    );
    when(store.requiresPassword).thenAnswer((_) async => false);
    when(store.isVaultReady).thenAnswer((_) async => true);
    when(store.usesSqlCipher).thenAnswer((_) async => false);
    when(store.databaseUnlockCredential).thenAnswer((_) async => null);
    when(() => store.accessEpoch).thenReturn(1);
    when(store.recoverLegacyPassword).thenAnswer((_) async => null);
    when(store.requiresAuthentication).thenAnswer((_) async => true);
    when(store.prepareUnlock).thenAnswer((_) async {});
    when(store.isOrphaned).thenAnswer((_) async => false);
    settingsValues = <String, String>{};
    when(
      () => settings.read(key: any(named: 'key')),
    ).thenAnswer((call) async => settingsValues[call.namedArguments[#key]]);
    when(
      () => settings.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((call) async {
      settingsValues[call.namedArguments[#key] as String] =
          call.namedArguments[#value] as String;
    });
    when(() => settings.delete(key: any(named: 'key'))).thenAnswer((
      call,
    ) async {
      settingsValues.remove(call.namedArguments[#key]);
    });
    when(
      () => auth.authenticate(
        localizedReason: 'Unlock Authora to view your verification codes',
        persistAcrossBackgrounding: true,
        biometricOnly: any(named: 'biometricOnly', that: isFalse),
      ),
    ).thenAnswer((_) async => true);
  });

  Future<bool> challenge() => auth.authenticate(
    localizedReason: 'Unlock Authora to view your verification codes',
    persistAcrossBackgrounding: true,
    biometricOnly: any(named: 'biometricOnly', that: isFalse),
  );

  test('missing saved password keeps the vault locked', () async {
    when(store.requiresPassword).thenAnswer((_) async => true);
    expect(await service.unlockAccounts(), isFalse);
    verifyNever(store.prepareUnlock);
    verifyNever(challenge);
  });

  test('password-only mode never tries a saved or legacy credential', () async {
    when(store.requiresPassword).thenAnswer((_) async => true);
    when(
      () => remembered.canRememberFor(RememberedUnlock.device),
    ).thenAnswer((_) async => false);
    expect(await service.unlockAccounts(), isFalse);
    verifyNever(() => remembered.read(any()));
    verifyNever(store.recoverLegacyPassword);
    verifyNever(store.prepareUnlock);
  });

  test(
    'Android onboarding and manual unlock work without a phone lock',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      when(auth.isDeviceSupported).thenAnswer((_) async => false);
      when(() => store.setVaultPassword('Vault123!')).thenAnswer((_) async {});
      when(
        () => store.prepareUnlock(password: any(named: 'password')),
      ).thenAnswer((_) async {});
      // Exercise the real shortcut store rather than a mock that could hide
      // accidental biometric storage calls on the password-only path.
      service = SecurityService(
        storage: settings,
        localAuthentication: auth,
        accountStore: store,
      );
      expect(await service.setupVaultPassword(() async => 'Vault123!'), isTrue);
      verify(() => store.setVaultPassword('Vault123!')).called(1);
      verifyNever(
        () => settings.write(
          key: RememberedVaultPassword.recordKey,
          value: any(named: 'value'),
        ),
      );
      when(store.requiresPassword).thenAnswer((_) async => true);
      service.clearVaultKey();
      expect(await service.unlockAccounts(), isFalse);
      expect(await service.unlockWithPassword(() async => 'Vault123!'), isTrue);
      verify(() => store.prepareUnlock(password: 'Vault123!')).called(1);
      verifyNever(challenge);
    },
  );

  test(
    'password unlock without app lock never authenticates the device',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      expect(await service.unlockWithPassword(() async => 'Vault123!'), isTrue);
      verify(() => store.prepareUnlock(password: 'Vault123!')).called(1);
      verifyNever(challenge);
    },
  );

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  ]) {
    test('$platform app access challenge precedes password unlock', () async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      when(() => settings.read(key: 'authly.app_lock.enabled'))
          .thenAnswer((_) async => 'true');
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      expect(await service.unlockWithPassword(() async => 'Vault123!'), isTrue);
      verifyInOrder([
        challenge,
        () => store.prepareUnlock(password: 'Vault123!'),
      ]);
    });
  }

  test('cancelled app authentication never requests or releases the vault password', () async {
    when(() => settings.read(key: 'authly.app_lock.enabled'))
        .thenAnswer((_) async => 'true');
    when(challenge).thenAnswer((_) async => false);
    var requested = false;
    expect(
      await service.unlockWithPassword(() async {
        requested = true;
        return 'Vault123!';
      }),
      isFalse,
    );
    expect(requested, isFalse);
    verifyNever(store.prepareUnlock);
  });

  test(
    'cancelled password and invalid password keep the vault locked',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      expect(await service.unlockWithPassword(() async => null), isFalse);
      when(() => store.prepareUnlock(password: 'Wrong123!'))
          .thenThrow(const FormatException());
      expect(
        await service.unlockWithPassword(() async => 'Wrong123!'),
        isFalse,
      );
      verify(store.clearVaultKey).called(4);
    },
  );

  test(
    'backgrounding while asking for a password discards the unlock',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      var epoch = 1;
      when(() => store.accessEpoch).thenAnswer((_) => epoch);
      expect(
        await service.unlockWithPassword(() async {
          epoch++;
          return 'Vault123!';
        }),
        isFalse,
      );
      verifyNever(() => store.prepareUnlock(password: 'Vault123!'));
    },
  );

  test(
    'saved password is never reused when app lock is off',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => settings.read(key: 'tokn.vault_password.v1'))
          .thenAnswer((_) async => 'Vault123!');
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      expect(await service.unlockAccounts(), isFalse);
      var prompts = 0;
      expect(
        await service.unlockWithPassword(() async {
          prompts++;
          return 'Vault123!';
        }),
        isTrue,
      );
      expect(prompts, 1);
      verify(() => store.prepareUnlock(password: 'Vault123!')).called(1);
      verifyNever(challenge);
    },
  );

  test(
    'legacy password is verified before being saved for future app opens',
    () async {
      settingsValues['authly.app_lock.enabled'] = 'true';
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(store.recoverLegacyPassword).thenAnswer((_) async => 'Vault123!');
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      expect(await service.unlockAccounts(), isTrue);
      verifyInOrder([
        challenge,
        () => store.prepareUnlock(password: 'Vault123!'),
        () => remembered.write('Vault123!', RememberedUnlock.biometric),
      ]);
    },
  );

  test('failed biometric authentication never reads vault data or the saved password', () async {
    when(() => settings.read(key: 'authly.app_lock.enabled'))
        .thenAnswer((_) async => 'true');
    when(challenge).thenAnswer((_) async => false);
    expect(await service.unlockAccounts(), isFalse);
    verifyNever(() => settings.read(key: 'tokn.vault_password.v1'));
    verifyNever(store.requiresPassword);
    verifyNever(store.recoverLegacyPassword);
    verifyNever(store.prepareUnlock);
  });

  test(
    'successful biometric authentication precedes every vault access',
    () async {
      when(() => settings.read(key: 'authly.app_lock.enabled'))
          .thenAnswer((_) async => 'true');
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => settings.read(key: 'tokn.vault_password.v1'))
          .thenAnswer((_) async => 'Vault123!');
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      expect(await service.unlockAccounts(), isTrue);
      verifyInOrder([
        challenge,
        store.requiresPassword,
        () => settings.read(key: 'tokn.vault_password.v1'),
        () => store.prepareUnlock(password: 'Vault123!'),
      ]);
    },
  );

  test('settings load checks password metadata without inspecting the locked vault', () async {
    when(store.passwordProtectionStatus).thenAnswer((_) async => true);
    expect(await service.hasVaultPassword(metadataOnly: true), isTrue);
    verifyNever(store.requiresPassword);
    verifyNever(store.recoverLegacyPassword);
  });

  test('app lock toggle only persists its preference', () async {
    for (final enabled in [true, false]) {
      await service.setAppLockEnabled(enabled);
      verify(
        () => settings.write(
          key: 'authly.app_lock.enabled',
          value: enabled.toString(),
        ),
      ).called(1);
      verifyNever(() => store.setAuthenticationRequired(enabled));
    }
  });

  test('both app lock setting changes use a fresh device challenge', () async {
    expect(await service.authenticateAppLockChange(true), isTrue);
    expect(await service.authenticateAppLockChange(false), isTrue);
    verify(challenge).called(2);
  });

  test(
    'password presence and legacy key protection do not enable app lock',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      expect(await service.isAppLockEnabled(), isFalse);
      expect(await service.isBiometricUnlockEnabled(), isFalse);
    },
  );

  test(
    'app access with no vault password uses device authentication only',
    () async {
      when(() => settings.read(key: 'authly.app_lock.enabled'))
          .thenAnswer((_) async => 'true');
      expect(await service.unlockAccounts(), isTrue);
      verify(challenge).called(1);
      verifyNever(store.prepareUnlock);
    },
  );

  test(
    'onboarding cannot complete until the vault password is configured',
    () async {
      await expectLater(service.setOnboardingComplete(), throwsStateError);
      verifyNever(
        () => settings.write(key: 'authly.onboarding.complete', value: 'true'),
      );
      when(store.requiresPassword).thenAnswer((_) async => true);
      await service.setOnboardingComplete();
      verify(
        () => settings.write(key: 'authly.onboarding.complete', value: 'true'),
      ).called(1);
    },
  );

  test('grid view defaults to list and persists either layout', () async {
    expect(await service.isGridViewEnabled(), isFalse);
    when(() => settings.read(key: 'authly.accounts.grid_view'))
        .thenAnswer((_) async => 'true');
    expect(await service.isGridViewEnabled(), isTrue);
    await service.setGridViewEnabled(false);
    verify(
      () => settings.write(key: 'authly.accounts.grid_view', value: 'false'),
    ).called(1);
    await service.setGridViewEnabled(true);
    verify(
      () => settings.write(key: 'authly.accounts.grid_view', value: 'true'),
    ).called(1);
  });

  test(
    'tap to copy is on by default, except for hidden codes, and an explicit '
    'saved choice always wins',
    () async {
      Future<void> expectEnabled(Matcher matcher) async {
        expect(await service.isTapToCopyEnabled(), matcher);
        final deferred = await service.loadDeferredSettings();
        expect(deferred.tapToCopyEnabled, matcher);
      }

      void save(String key, String value) => when(
        () => settings.read(key: key),
      ).thenAnswer((_) async => value);

      await expectEnabled(isTrue);
      save('authly.tap_to_copy.enabled', 'false');
      await expectEnabled(isFalse);

      // Copying hidden codes needs an authenticated choice, never a default.
      when(() => settings.read(key: 'authly.tap_to_copy.enabled'))
          .thenAnswer((_) async => null);
      save('authly.hide_codes.enabled', 'true');
      await expectEnabled(isFalse);
      save('authly.tap_to_copy.enabled', 'true');
      await expectEnabled(isTrue);
      await service.setTapToCopyEnabled(false);
      verify(
        () => settings.write(key: 'authly.tap_to_copy.enabled', value: 'false'),
      ).called(1);
    },
  );

  test(
    'biometric capability does not depend on screen privacy support',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      when(() => auth.isDeviceSupported()).thenAnswer((_) async => true);
      expect(await service.canAuthenticate(), isTrue);
    },
  );

  test('missing device support reports cannot authenticate', () async {
    when(auth.isDeviceSupported).thenAnswer((_) async => false);
    when(auth.getAvailableBiometrics).thenThrow(Exception('unsupported'));
    expect(await service.canAuthenticate(), isFalse);
  });

  test('locale defaults to system and persists the selection', () async {
    expect(await service.localeCode(), 'system');
    await service.setLocaleCode('ne');
    verify(
      () => settings.write(key: 'authly.locale', value: 'ne'),
    ).called(1);
  });

  test('device challenge uses Nepali when Nepali locale is stored', () async {
    settingsValues['authly.app_lock.enabled'] = 'true';
    when(() => settings.read(key: 'authly.locale'))
        .thenAnswer((_) async => 'ne');
    Future<bool> nepaliChallenge() => auth.authenticate(
      localizedReason: 'भेरिफिकेसन कोड हेर्न Authora खोल्नुहोस्',
      persistAcrossBackgrounding: true,
      biometricOnly: any(named: 'biometricOnly', that: isFalse),
    );
    when(nepaliChallenge).thenAnswer((_) async => true);
    expect(await service.authenticate(), isTrue);
    verify(nepaliChallenge).called(1);
    verifyNever(challenge);
  });
  test(
    'native protected read denial never falls back to legacy password',
    () async {
      when(() => settings.read(key: 'authly.app_lock.enabled'))
          .thenAnswer((_) async => 'true');
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => remembered.read(RememberedUnlock.biometric))
          .thenThrow(StateError('Authentication canceled'));
      expect(await service.unlockAccounts(), isFalse);
      verifyNever(() => settings.read(key: RememberedVaultPassword.legacyKey));
      verifyNever(store.recoverLegacyPassword);
      verifyNever(store.prepareUnlock);
    },
  );

  test(
    'existing v2 record never downgrades to a leftover legacy credential',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(remembered.hasRecord).thenAnswer((_) async => true);
      when(() => settings.read(key: RememberedVaultPassword.legacyKey))
          .thenAnswer((_) async => 'Vault123!');
      expect(await service.unlockAccounts(), isFalse);
      verifyNever(() => settings.read(key: RememberedVaultPassword.legacyKey));
      verifyNever(store.recoverLegacyPassword);
    },
  );
  test('online icons are opt-in and persist both choices', () async {
    expect(await service.areOnlineIconsEnabled(), isFalse);
    when(() => settings.read(key: 'tokn.online_icons.enabled'))
        .thenAnswer((_) async => 'true');
    expect(await service.areOnlineIconsEnabled(), isTrue);
    for (final enabled in [false, true]) {
      await service.setOnlineIconsEnabled(enabled);
      verify(
        () => settings.write(
          key: 'tokn.online_icons.enabled',
          value: enabled.toString(),
        ),
      ).called(1);
    }
    verifyNever(challenge);
  });
  for (final manual in [false, true]) {
    test(
      '${manual ? "manual" : "startup"} biometric unlock uses one protected read and no separate prompt',
      () async {
        when(() => settings.read(key: 'authly.app_lock.enabled'))
            .thenAnswer((_) async => 'true');
        when(remembered.hasProtectedBiometricRecord)
            .thenAnswer((_) async => true);
        when(() => remembered.read(RememberedUnlock.biometric))
            .thenAnswer((_) async => 'Vault123!');
        when(store.requiresPassword).thenAnswer((_) async => true);
        when(() => store.prepareUnlock(password: 'Vault123!'))
            .thenAnswer((_) async {});
        final unlocked = manual
            ? await service.unlockWithPassword(
                () async => throw StateError('Must not prompt'),
              )
            : await service.unlockAccounts();
        expect(unlocked, isTrue);
        verifyNever(challenge);
        verifyInOrder([
          () => remembered.read(RememberedUnlock.biometric),
          store.requiresPassword,
          () => store.prepareUnlock(password: 'Vault123!'),
        ]);
        verifyNever(() => remembered.read(RememberedUnlock.biometric));
      },
    );
  }

  test('cancelled protected unlock never falls back to software auth or legacy storage', () async {
    when(() => settings.read(key: 'authly.app_lock.enabled'))
        .thenAnswer((_) async => 'true');
    when(remembered.hasProtectedBiometricRecord).thenAnswer((_) async => true);
    when(() => remembered.read(RememberedUnlock.biometric))
        .thenThrow(StateError('Canceled'));
    var requested = false;
    expect(
      await service.unlockWithPassword(() async {
        requested = true;
        return 'Vault123!';
      }),
      isFalse,
    );
    expect(requested, isFalse);
    verifyNever(challenge);
    verifyNever(store.requiresPassword);
    verifyNever(() => settings.read(key: RememberedVaultPassword.legacyKey));
    verifyNever(store.prepareUnlock);
  });

  test(
    'missing protected credential cannot unlock without authentication',
    () async {
      when(() => settings.read(key: 'authly.app_lock.enabled'))
          .thenAnswer((_) async => 'true');
      when(remembered.hasProtectedBiometricRecord)
          .thenAnswer((_) async => true);
      expect(await service.unlockAccounts(), isFalse);
      verifyNever(challenge);
      verifyNever(store.requiresPassword);
      verifyNever(store.prepareUnlock);
    },
  );

  test(
    'background lock during protected authentication discards the credential',
    () async {
      when(() => settings.read(key: 'authly.app_lock.enabled'))
          .thenAnswer((_) async => 'true');
      when(remembered.hasProtectedBiometricRecord)
          .thenAnswer((_) async => true);
      var epoch = 1;
      when(() => store.accessEpoch).thenAnswer((_) => epoch);
      when(() => remembered.read(RememberedUnlock.biometric))
          .thenAnswer((_) async {
            epoch++;
            return 'Vault123!';
          });
      expect(await service.unlockAccounts(), isFalse);
      verifyNever(store.requiresPassword);
      verifyNever(store.prepareUnlock);
    },
  );

  test(
    'recovery verifies the vault password without an app access challenge or a write',
    () async {
      when(() => settings.read(key: 'authly.app_lock.enabled'))
          .thenAnswer((_) async => 'true');
      when(() => settings.read(key: 'tokn.biometric.enabled'))
          .thenAnswer((_) async => 'true');
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      var requested = 0;
      expect(
        await service.recoverWithPassword(() async {
          requested++;
          return 'Vault123!';
        }),
        isTrue,
      );
      expect(requested, 1);
      verifyNever(challenge);
      verify(() => store.prepareUnlock(password: 'Vault123!')).called(1);
      // The password path never triggers a protected credential write.
      verifyNever(remembered.reset);
      verifyNever(() => remembered.write(any(), any()));
    },
  );

  test(
    'recovery with a wrong password resets nothing and keeps the vault locked',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => store.prepareUnlock(password: 'Wrong123!'))
          .thenThrow(const FormatException());
      expect(
        await service.recoverWithPassword(() async => 'Wrong123!'),
        isFalse,
      );
      verifyNever(remembered.reset);
      verifyNever(challenge);
    },
  );

  test('cancelling the recovery password resets nothing', () async {
    when(store.requiresPassword).thenAnswer((_) async => true);
    when(() => store.accessEpoch).thenReturn(1);
    expect(await service.recoverWithPassword(() async => null), isFalse);
    verifyNever(store.prepareUnlock);
    verifyNever(remembered.reset);
    verifyNever(challenge);
  });

  test(
    'recovery unlocks without writing the convenience credential',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      when(() => remembered.write(any(), any())).thenThrow(
        StateError('Cancelled'),
      );
      expect(
        await service.recoverWithPassword(() async => 'Vault123!'),
        isTrue,
      );
      verifyNever(remembered.reset);
      verifyNever(() => remembered.write(any(), any()));
      verify(() => store.prepareUnlock(password: 'Vault123!')).called(1);
    },
  );

  test('recovery requires a vault password and an account store', () async {
    when(store.requiresPassword).thenAnswer((_) async => false);
    var requested = false;
    expect(
      await service.recoverWithPassword(() async {
        requested = true;
        return 'Vault123!';
      }),
      isFalse,
    );
    expect(requested, isFalse);
    final noStore = SecurityService(
      rememberedPassword: remembered,
      storage: settings,
      localAuthentication: auth,
    );
    expect(
      await noStore.recoverWithPassword(() async => 'Vault123!'),
      isFalse,
    );
    verifyNever(store.prepareUnlock);
  });

  test(
    'backgrounding while asking for the recovery password discards the unlock',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      var epoch = 1;
      when(() => store.accessEpoch).thenAnswer((_) => epoch);
      expect(
        await service.recoverWithPassword(() async {
          epoch++;
          return 'Vault123!';
        }),
        isFalse,
      );
      verifyNever(store.prepareUnlock);
      verifyNever(remembered.reset);
    },
  );

  test(
    'finalizing the unlock ignores a convenience credential failure',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(store.usesSqlCipher).thenAnswer((_) async => true);
      when(store.databaseUnlockCredential).thenAnswer(
        (_) async => '${SecureAccountStore.databaseCredentialPrefix}{}',
      );
      when(() => store.accessEpoch).thenReturn(1);
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      when(() => store.finishPasswordUnlock(1)).thenAnswer((_) async {});
      when(() => remembered.write(any(), any())).thenThrow(
        StateError('Cancelled'),
      );
      expect(
        await service.recoverWithPassword(() async => 'Vault123!'),
        isTrue,
      );
      await expectLater(service.finalizeAccountUnlock(), completes);
    },
  );

  group('app lock changes are all-or-nothing', () {
    void storeDeviceRecord() {
      settingsValues[RememberedVaultPassword.recordKey] = jsonEncode({
        'mode': 'device',
        'password': 'Vault123!',
      });
    }

    void failRememberedWrite() {
      when(() => remembered.write(any(), any()))
          .thenThrow(StateError('Cancelled'));
    }

    test('switchToBiometrics leaves no flags on a failed write', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      storeDeviceRecord();
      when(() => remembered.read(any())).thenAnswer((_) async => 'Vault123!');
      when(() => remembered.writeAuthenticates()).thenAnswer((_) async => true);
      final before = Map.of(settingsValues);
      failRememberedWrite();

      await expectLater(
        service.switchToBiometrics(),
        throwsA(isA<StateError>()),
      );

      expect(settingsValues, before);
      verifyNever(challenge);
      expect(settingsValues['tokn.biometric.enabled'], isNull);
      expect(settingsValues['authly.app_lock.enabled'], isNull);
    });

    test('enabling app lock leaves it off when the write fails', () async {
      storeDeviceRecord();
      when(() => remembered.read(any())).thenAnswer((_) async => 'Vault123!');
      final before = Map.of(settingsValues);
      failRememberedWrite();

      await expectLater(
        service.setAppLockEnabled(true),
        throwsA(isA<StateError>()),
      );

      expect(settingsValues, before);
      expect(settingsValues['authly.app_lock.enabled'], isNull);
    });
  });

  group('loadCriticalSettings never opens the vault', () {
    test('a missing marker trusts only a completed onboarding', () async {
      settingsValues['authly.app_lock.enabled'] = 'true';
      var snapshot = await service.loadCriticalSettings();
      expect(snapshot.vaultPasswordEnabled, isFalse);

      settingsValues['authly.onboarding.complete'] = 'false';
      snapshot = await service.loadCriticalSettings();
      expect(snapshot.vaultPasswordEnabled, isFalse);

      settingsValues['authly.onboarding.complete'] = 'true';
      snapshot = await service.loadCriticalSettings();
      expect(snapshot.vaultPasswordEnabled, isTrue);
    });

    test('an explicit marker stays authoritative', () async {
      settingsValues['authly.app_lock.enabled'] = 'true';
      settingsValues['authly.onboarding.complete'] = 'false';
      settingsValues[SecureAccountStore.passwordProtectionKey] = 'true';
      expect(
        (await service.loadCriticalSettings()).vaultPasswordEnabled,
        isTrue,
      );

      settingsValues[SecureAccountStore.passwordProtectionKey] = 'false';
      expect(
        (await service.loadCriticalSettings()).vaultPasswordEnabled,
        isFalse,
      );
    });

    test('privacy-critical preferences load with the snapshot', () async {
      settingsValues['authly.hide_codes.enabled'] = 'true';
      settingsValues['authly.show_account_name.enabled'] = 'false';
      final snapshot = await service.loadCriticalSettings();
      expect(snapshot.hideCodes, isTrue);
      expect(snapshot.showAccountName, isFalse);

      settingsValues.remove('authly.hide_codes.enabled');
      settingsValues.remove('authly.show_account_name.enabled');
      final defaults = await service.loadCriticalSettings();
      expect(defaults.hideCodes, isFalse);
      expect(defaults.showAccountName, isTrue);
    });
  });

  group('orphaned vault', () {
    test('loadCriticalSettings reports the orphaned flag', () async {
      when(store.isOrphaned).thenAnswer((_) async => true);
      expect((await service.loadCriticalSettings()).vaultMissing, isTrue);

      when(store.isOrphaned).thenAnswer((_) async => false);
      expect((await service.loadCriticalSettings()).vaultMissing, isFalse);
    });

    test('reset clears security settings and keeps appearance', () async {
      when(store.discardOrphanedVault).thenAnswer((_) async {});
      settingsValues['authly.app_lock.enabled'] = 'true';
      settingsValues['tokn.biometric.enabled'] = 'true';
      settingsValues['authly.onboarding.complete'] = 'true';
      settingsValues['tokn.app_pin.v1'] = 'pin';
      settingsValues['authly.theme_mode'] = 'dark';
      settingsValues['authly.accent_color'] = 'indigo';
      settingsValues['authly.locale'] = 'ne';

      await service.resetOrphanedVault();

      verify(store.discardOrphanedVault).called(1);
      verify(remembered.reset).called(1);
      verify(store.clearVaultKey).called(1);
      expect(settingsValues.containsKey('authly.app_lock.enabled'), isFalse);
      expect(settingsValues.containsKey('tokn.biometric.enabled'), isFalse);
      expect(settingsValues.containsKey('authly.onboarding.complete'), isFalse);
      expect(settingsValues.containsKey('tokn.app_pin.v1'), isFalse);
      expect(settingsValues['authly.theme_mode'], 'dark');
      expect(settingsValues['authly.accent_color'], 'indigo');
      expect(settingsValues['authly.locale'], 'ne');
    });

    test('a refused discard leaves the security settings untouched', () async {
      when(store.discardOrphanedVault).thenThrow(
        StateError('The encrypted database is still present.'),
      );
      settingsValues['authly.app_lock.enabled'] = 'true';
      settingsValues['authly.onboarding.complete'] = 'true';

      await expectLater(
        service.resetOrphanedVault(),
        throwsStateError,
      );

      expect(settingsValues['authly.app_lock.enabled'], 'true');
      expect(settingsValues['authly.onboarding.complete'], 'true');
      verifyNever(remembered.reset);
      verifyNever(store.clearVaultKey);
    });
  });
}
