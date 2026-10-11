import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:auth_app/presentation/auth/bloc/auth_event.dart';
import 'package:auth_app/presentation/auth/bloc/auth_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'dart:async';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

void main() {
  late _MockSecurityRepository repository;

  setUp(() {
    repository = _MockSecurityRepository();
    when(repository.unlockAccounts).thenAnswer((_) async => false);
    when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
    when(repository.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: true,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: false,
      ),
    );
  });

  blocTest<AuthBloc, AuthState>(
    'revokes secret access in the background even when app lock is off',
    build: () => AuthBloc(repository),
    act: (bloc) async {
      bloc.add(const AuthEvent.load());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const AuthEvent.lock());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const AuthEvent.resume());
    },
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(
        status: AuthStatus.loaded,
        secretsAccessible: true,
      ),
      const AuthState(status: AuthStatus.loaded),
      const AuthState(
        status: AuthStatus.loaded,
        secretsAccessible: true,
      ),
    ],
  );

  for (final appLock in [false, true]) {
    test(
      'saved password automatically restores vault access with app lock $appLock',
      () async {
        when(repository.loadSettings).thenAnswer(
          (_) async => SecuritySettings(
            appLockEnabled: appLock,
            vaultPasswordEnabled: true,
            screenPrivacyEnabled: true,
            hideCodes: false,
            showNextCode: false,
            themeMode: 'system',
            accentColor: 'emerald',
            deviceAccent: null,
            onboardingComplete: true,
          ),
        );
        when(repository.unlockAccounts).thenAnswer((_) async => true);
        final bloc = AuthBloc(repository);
        addTearDown(bloc.close);
        bloc.add(const AuthEvent.load());
        await bloc.stream.firstWhere((s) => s.secretsAccessible);
        verify(repository.unlockAccounts).called(1);
        verifyNever(() => repository.unlockWithPassword(any()));
        bloc.add(const AuthEvent.lock());
        await bloc.stream.firstWhere((s) => s.isLocked);
        bloc.add(const AuthEvent.resume());
        await bloc.stream.firstWhere((s) => s.secretsAccessible);
        verify(repository.unlockAccounts).called(1);
      },
    );
  }

  test(
    'decryption progress appears only after authentication and clears on lock',
    () async {
      void Function()? started;
      when(() => repository.setVaultUnlockStarted(any())).thenAnswer((call) {
        started = call.positionalArguments.single as void Function()?;
      });
      when(repository.loadSettings).thenAnswer(
        (_) async => const SecuritySettings(
          appLockEnabled: true,
          vaultPasswordEnabled: true,
          screenPrivacyEnabled: true,
          hideCodes: false,
          showNextCode: false,
          themeMode: 'system',
          accentColor: 'emerald',
          deviceAccent: null,
          onboardingComplete: true,
        ),
      );
      final pending = Completer<bool>();
      when(repository.unlockAccounts).thenAnswer((_) => pending.future);
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticating,
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, AuthStatus.authenticating);
      started!();
      expect(bloc.state.status, AuthStatus.decrypting);
      expect(bloc.state.secretsAccessible, isFalse);
      bloc.add(const AuthEvent.lock());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.loaded,
      );
      expect(bloc.state.isLocked, isTrue);
      pending.complete(true);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.secretsAccessible, isFalse);
    },
  );

  const lockedSettings = SecuritySettings(
    appLockEnabled: true,
    screenPrivacyEnabled: true,
    hideCodes: false,
    showNextCode: false,
    themeMode: 'system',
    accentColor: 'emerald',
    deviceAccent: null,
    onboardingComplete: false,
  );

  test('native picker suspends secrets without adding an app lock', () async {
    when(repository.loadSettings).thenAnswer((_) async => lockedSettings);
    when(repository.unlockAccounts).thenAnswer((_) async => true);
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere((s) => s.secretsAccessible);
    bloc.suspendForNativeInteraction();
    await bloc.stream.firstWhere((s) => s.nativeSuspended);
    expect(bloc.state.secretsAccessible, isTrue);
    expect(bloc.state.isLocked, isFalse);
    expect(bloc.state.nativeSuspended, isTrue);
    bloc.add(const AuthEvent.resume());
    await bloc.stream.firstWhere((s) => !s.nativeSuspended);
    expect(bloc.state.isLocked, isFalse);
    verify(repository.unlockAccounts).called(1);
  });

  test('background during startup never starts authentication', () async {
    final settings = Completer<SecuritySettings>();
    when(repository.loadSettings).thenAnswer((_) => settings.future);
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.loading,
    );
    bloc.add(const AuthEvent.lock());
    await Future<void>.delayed(Duration.zero);
    settings.complete(lockedSettings);
    await bloc.stream.firstWhere((s) => s.status == AuthStatus.loaded);
    expect(bloc.state.isLocked, isTrue);
    expect(bloc.state.secretsAccessible, isFalse);
    verifyNever(repository.unlockAccounts);
  });

  test('resume during settings loading does not expose secrets', () async {
    final settings = Completer<SecuritySettings>();
    when(repository.loadSettings).thenAnswer((_) => settings.future);
    when(repository.unlockAccounts).thenAnswer((_) async => false);
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.loading,
    );
    bloc.add(const AuthEvent.resume());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state.secretsAccessible, isFalse);
    settings.complete(lockedSettings);
    await bloc.stream.firstWhere((s) => s.errorMessage != null);
    expect(bloc.state.secretsAccessible, isFalse);
  });

  test(
    'stale authentication cannot override a newer background lock',
    () async {
      final authentication = Completer<bool>();
      when(repository.loadSettings).thenAnswer((_) async => lockedSettings);
      when(repository.unlockAccounts).thenAnswer((_) => authentication.future);
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticating,
      );
      bloc.add(const AuthEvent.lock());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.loaded,
      );
      authentication.complete(true);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(bloc.state.isLocked, isTrue);
      expect(bloc.state.secretsAccessible, isFalse);
    },
  );

  test('settings refresh preserves an existing lock', () async {
    when(repository.loadSettings).thenAnswer((_) async => lockedSettings);
    when(repository.unlockAccounts).thenAnswer((_) async => false);
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere((s) => s.errorMessage != null);
    bloc.add(const AuthEvent.refresh());
    await bloc.stream.firstWhere((s) => s.errorMessage == null);
    expect(bloc.state.isLocked, isTrue);
    expect(bloc.state.secretsAccessible, isFalse);
  });

  test('background during vault migration discards the unlock', () async {
    final migration = Completer<void>();
    final started = Completer<void>();
    when(repository.loadSettings).thenAnswer((_) async => lockedSettings);
    when(repository.unlockAccounts).thenAnswer((_) async => true);
    when(repository.finalizeAccountUnlock).thenAnswer((_) {
      started.complete();
      return migration.future;
    });
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.load());
    await started.future;
    bloc.add(const AuthEvent.lock());
    await bloc.stream.firstWhere((s) => s.status == AuthStatus.loaded);
    migration.complete();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(bloc.state.isLocked, isTrue);
    expect(bloc.state.secretsAccessible, isFalse);
    verify(repository.clearVaultKey).called(greaterThanOrEqualTo(1));
  });
  test(
    'password setup survives native suspension without a second unlock',
    () async {
      final passwordSetup = Completer<bool>();
      when(() => repository.setupVaultPassword(any()))
          .thenAnswer((_) => passwordSetup.future);
      when(repository.setOnboardingComplete).thenAnswer((_) async {});
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere((s) => s.secretsAccessible);
      bloc.add(
        AuthEvent.completeOnboarding(requestPassword: () async => 'Vault123!'),
      );
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.settingPassword,
      );
      bloc.suspendForNativeInteraction();
      await bloc.stream.firstWhere((s) => s.nativeSuspended);
      expect(bloc.state.secretsAccessible, isTrue);
      passwordSetup.complete(true);
      await bloc.stream.firstWhere((s) => s.onboardingComplete);
      expect(bloc.state.isLocked, isFalse);
      bloc.add(const AuthEvent.resume());
      await bloc.stream.firstWhere((s) => !s.nativeSuspended);
      expect(bloc.state.secretsAccessible, isTrue);
      verifyNever(repository.unlockAccounts);
      verifyNever(repository.clearVaultKey);
      verify(repository.setOnboardingComplete).called(1);
    },
  );

  test(
    'real background during password setup cannot finish into home',
    () async {
      final passwordSetup = Completer<bool>();
      when(() => repository.setupVaultPassword(any()))
          .thenAnswer((_) => passwordSetup.future);
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere((s) => s.secretsAccessible);
      bloc.add(
        AuthEvent.completeOnboarding(requestPassword: () async => 'Vault123!'),
      );
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.settingPassword,
      );
      bloc.add(const AuthEvent.lock());
      await bloc.stream.firstWhere((s) => !s.secretsAccessible);
      passwordSetup.complete(true);
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.onboardingComplete, isFalse);
      expect(bloc.state.secretsAccessible, isFalse);
      expect(bloc.state.vaultPasswordEnabled, isTrue);
      expect(bloc.state.isLocked, isTrue);
      verifyNever(repository.setOnboardingComplete);
    },
  );

  test(
    'native resume during authentication never starts a second challenge',
    () async {
      when(repository.loadSettings).thenAnswer((_) async => lockedSettings);
      final challenge = Completer<bool>();
      when(repository.unlockAccounts).thenAnswer((_) => challenge.future);
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticating,
      );
      bloc.suspendForNativeInteraction();
      await bloc.stream.firstWhere((s) => s.nativeSuspended);
      bloc.add(const AuthEvent.resume());
      await bloc.stream.firstWhere((s) => !s.nativeSuspended);
      challenge.complete(false);
      await bloc.stream.firstWhere((s) => s.errorMessage != null);
      verify(repository.unlockAccounts).called(1);
    },
  );
}
