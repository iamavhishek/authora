import 'package:auth_app/data/services/secure_account_store.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';
import 'package:mocktail/mocktail.dart';

class _LocalAuthentication extends Mock implements LocalAuthentication {}

class _SecureAccountStore extends Mock implements SecureAccountStore {}

class _Storage extends Mock implements FlutterSecureStorage {}

void main() {
  late _LocalAuthentication auth;
  late _SecureAccountStore store;
  late SecurityService service;
  late _Storage settings;

  setUp(() {
    auth = _LocalAuthentication();
    store = _SecureAccountStore();
    settings = _Storage();
    service = SecurityService(
      storage: settings,
      localAuthentication: auth,
      accountStore: store,
    );
    when(store.requiresPassword).thenAnswer((_) async => false);
    when(store.requiresAuthentication).thenAnswer((_) async => true);
    when(store.prepareUnlock).thenAnswer((_) async {});
    when(() => store.prepareUnlock(biometric: true)).thenAnswer((_) async {});
    when(
      () => settings.read(key: any(named: 'key')),
    ).thenAnswer((_) async => null);
    when(
      () => settings.write(
        key: any(named: 'key'),
        value: any(named: 'value'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => auth.authenticate(
        localizedReason: 'Unlock Tokn to view your verification codes',
        persistAcrossBackgrounding: true,
      ),
    ).thenAnswer((_) async => true);
  });

  Future<bool> challenge() => auth.authenticate(
    localizedReason: 'Unlock Tokn to view your verification codes',
    persistAcrossBackgrounding: true,
  );

  test(
    'password-only vault restores its saved local credentials',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(store.requiresAuthentication).thenAnswer((_) async => false);
      expect(await service.unlockAccounts(), isTrue);
      verify(() => store.prepareUnlock(biometric: true)).called(1);
    },
  );

  test('protected password vault unlocks with one mobile key read and no password prompt', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    when(store.requiresPassword).thenAnswer((_) async => true);
    when(() => settings.read(key: 'tokn.biometric_unlock.enabled'))
        .thenAnswer((_) async => 'true');
    var passwordRequested = false;
    expect(
      await service.unlockWithPassword(() async {
        passwordRequested = true;
        return 'Vault123!';
      }),
      isTrue,
    );
    expect(passwordRequested, isFalse);
    verify(() => store.prepareUnlock(biometric: true)).called(1);
    verifyNever(
      () => auth.authenticate(
        localizedReason: any(named: 'localizedReason'),
        persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
      ),
    );
  });

  test('desktop authenticates before reading quick-unlock key', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    when(store.requiresPassword).thenAnswer((_) async => true);
    when(() => settings.read(key: 'tokn.biometric_unlock.enabled'))
        .thenAnswer((_) async => 'true');
    when(challenge).thenAnswer((_) async => false);
    expect(await service.unlockAccounts(), isFalse);
    verifyNever(() => store.prepareUnlock(biometric: true));
    when(challenge).thenAnswer((_) async => true);
    expect(await service.unlockAccounts(), isTrue);
    verify(() => store.prepareUnlock(biometric: true)).called(1);
  });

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

  test(
    'password-only vault unlock does not require device authentication',
    () async {
      when(store.requiresPassword).thenAnswer((_) async => true);
      when(store.requiresAuthentication).thenAnswer((_) async => false);
      when(() => store.accessEpoch).thenReturn(1);
      when(() => store.prepareUnlock(password: 'Vault123!'))
          .thenAnswer((_) async {});
      expect(await service.unlockWithPassword(() async => 'Vault123!'), isTrue);
      verify(() => store.prepareUnlock(biometric: true)).called(1);
      verifyNever(
        () => auth.authenticate(
          localizedReason: any(named: 'localizedReason'),
          persistAcrossBackgrounding: any(named: 'persistAcrossBackgrounding'),
        ),
      );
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
    'tap to copy is off by default and reads an explicit saved choice',
    () async {
      expect(await service.isTapToCopyEnabled(), isFalse);
      when(() => settings.read(key: 'authly.tap_to_copy.enabled'))
          .thenAnswer((_) async => 'true');
      expect(await service.isTapToCopyEnabled(), isTrue);
      await service.setTapToCopyEnabled(false);
      verify(
        () => settings.write(key: 'authly.tap_to_copy.enabled', value: 'false'),
      ).called(1);
    },
  );

  test(
    'enabling on Android defers authentication to the protected key operation',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      expect(await service.authenticateAppLockChange(true), isTrue);
      verifyNever(challenge);
    },
  );

  test(
    'cancelled protected key setup never persists app lock as enabled',
    () async {
      when(() => store.setAuthenticationRequired(true))
          .thenThrow(StateError('Authentication cancelled'));
      await expectLater(service.setAppLockEnabled(true), throwsStateError);
      verifyNever(
        () => settings.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
        ),
      );
    },
  );

  test('disabling app lock still requires a fresh device challenge', () async {
    when(challenge).thenAnswer((_) async => false);
    expect(await service.authenticateAppLockChange(false), isFalse);
    verify(challenge).called(1);
  });

  test(
    'cancelled protected key authentication leaves the vault locked',
    () async {
      when(store.prepareUnlock)
          .thenThrow(StateError('Authentication cancelled'));
      expect(await service.unlockAccounts(), isFalse);
      verify(store.prepareUnlock).called(1);
      verify(store.clearVaultKey).called(2);
      verifyNever(challenge);
    },
  );

  test(
    'each unlock requires fresh authentication before releasing the vault key',
    () async {
      expect(await service.unlockAccounts(), isTrue);
      expect(await service.unlockAccounts(), isTrue);
      verifyInOrder([
        store.clearVaultKey,
        store.requiresAuthentication,
        store.prepareUnlock,
        store.clearVaultKey,
        store.requiresAuthentication,
        store.prepareUnlock,
      ]);
      verifyNever(challenge);
    },
  );

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    test(
      '$platform protected unlock uses only the vault authentication',
      () async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        expect(await service.unlockAccounts(), isTrue);
        verify(store.prepareUnlock).called(1);
        verifyNever(challenge);
      },
    );
    test('$platform cancelled vault authentication stays locked', () async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      when(store.prepareUnlock)
          .thenThrow(StateError('Authentication cancelled'));
      expect(await service.unlockAccounts(), isFalse);
      verify(store.prepareUnlock).called(1);
      verifyNever(challenge);
    });
  }

  test('native authentication errors keep the vault closed', () async {
    when(store.requiresAuthentication).thenAnswer((_) async => false);
    when(challenge).thenThrow(Exception('Device authentication unavailable'));
    expect(await service.unlockAccounts(), isFalse);
    verifyNever(store.prepareUnlock);
  });

  test('failure to release the protected key cannot unlock the app', () async {
    when(store.prepareUnlock).thenThrow(StateError('Key unavailable'));
    expect(await service.unlockAccounts(), isFalse);
    verify(store.clearVaultKey).called(2);
  });

  test(
    'legacy vault unlock still requires explicit device authentication',
    () async {
      when(store.requiresAuthentication).thenAnswer((_) async => false);
      when(challenge).thenAnswer((_) async => true);
      expect(await service.unlockAccounts(), isTrue);
      verify(challenge).called(1);
      verifyNever(store.prepareUnlock);
    },
  );

  test('cancelled legacy authentication cannot unlock', () async {
    when(store.requiresAuthentication).thenAnswer((_) async => false);
    when(challenge).thenAnswer((_) async => false);
    expect(await service.unlockAccounts(), isFalse);
    verifyNever(store.prepareUnlock);
  });

  test('macOS challenges before unwrapping an app-locked vault', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    when(challenge).thenAnswer((_) async => true);
    expect(await service.unlockAccounts(), isTrue);
    verifyInOrder([challenge, store.prepareUnlock]);
  });

  test(
    'macOS keeps the vault closed when the challenge is cancelled',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      when(challenge).thenAnswer((_) async => false);
      expect(await service.unlockAccounts(), isFalse);
      verifyNever(store.prepareUnlock);
    },
  );

  test(
    'device capability check does not depend on screen privacy support',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      when(() => auth.isDeviceSupported()).thenAnswer((_) async => true);
      expect(await service.canAuthenticate(), isTrue);
    },
  );

  test('missing device support reports cannot authenticate', () async {
    when(() => auth.isDeviceSupported()).thenThrow(Exception('unsupported'));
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
    when(
      () => settings.read(key: any(named: 'key')),
    ).thenAnswer((_) async => 'ne');
    Future<bool> nepaliChallenge() => auth.authenticate(
      localizedReason: 'भेरिफिकेसन कोड हेर्न Tokn खोल्नुहोस्',
      persistAcrossBackgrounding: true,
    );
    when(nepaliChallenge).thenAnswer((_) async => true);
    expect(await service.authenticate(), isTrue);
    verify(nepaliChallenge).called(1);
    verifyNever(challenge);
  });
}
