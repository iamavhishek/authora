import 'dart:async';

import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

class _FakeTimer implements Timer {
  _FakeTimer(this.callback);
  final void Function() callback;
  bool _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

/// Controllable wall clock, monotonic clock and timer source for bloc tests.
class _FakeClock {
  DateTime wall = DateTime(2026, 1, 1, 12);
  Duration mono = Duration.zero;
  final List<_FakeTimer> timers = [];

  Timer create(Duration duration, void Function() callback) {
    final timer = _FakeTimer(callback);
    timers.add(timer);
    return timer;
  }

  void advance(Duration duration) {
    wall = wall.add(duration);
    mono += duration;
  }

  void fireTimers() {
    for (final timer in List<_FakeTimer>.of(timers)) {
      timer.fire();
    }
  }
}

void main() {
  late _MockSecurityRepository repository;

  setUp(() {
    repository = _MockSecurityRepository();
    when(repository.unlockAccounts).thenAnswer((_) async => false);
    when(repository.isVaultReady).thenAnswer((_) async => true);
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
        final bloc = AuthBloc(
          repository,
          graceDuration: Duration.zero,
        );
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

  Future<AuthBloc> unlockedBlocWithClock(_FakeClock clock) async {
    when(repository.loadSettings).thenAnswer((_) async => lockedSettings);
    when(repository.unlockAccounts).thenAnswer((_) async => true);
    when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
    final bloc = AuthBloc(
      repository,
      now: () => clock.wall,
      monotonic: () => clock.mono,
      timerFactory: clock.create,
    );
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere((s) => s.secretsAccessible);
    return bloc;
  }

  test('background within the grace period resumes without locking', () async {
    final clock = _FakeClock();
    final bloc = await unlockedBlocWithClock(clock);
    bloc.add(const AuthEvent.lock());
    await bloc.stream.firstWhere((s) => s.covered);
    expect(bloc.state.secretsAccessible, isTrue);
    expect(bloc.state.isLocked, isFalse);
    clock.advance(const Duration(seconds: 10));
    bloc.add(const AuthEvent.resume());
    await bloc.stream.firstWhere((s) => !s.covered);
    expect(bloc.state.secretsAccessible, isTrue);
    expect(bloc.state.isLocked, isFalse);
    verify(repository.unlockAccounts).called(1);
    verifyNever(repository.clearVaultKey);
  });

  test(
    'background at the grace boundary performs a real lock then one unlock',
    () async {
      final clock = _FakeClock();
      final bloc = await unlockedBlocWithClock(clock);
      bloc.add(const AuthEvent.lock());
      await bloc.stream.firstWhere((s) => s.covered);
      clock.advance(const Duration(seconds: 30));
      bloc.add(const AuthEvent.resume());
      await bloc.stream.firstWhere((s) => s.secretsAccessible && !s.isLocked);
      expect(bloc.state.covered, isFalse);
      verify(repository.clearVaultKey).called(greaterThanOrEqualTo(1));
      verify(repository.unlockAccounts).called(2);
    },
  );

  test(
    'a repeated background signal does not extend the grace window',
    () async {
      final clock = _FakeClock();
      final bloc = await unlockedBlocWithClock(clock);
      bloc.add(const AuthEvent.lock());
      await bloc.stream.firstWhere((s) => s.covered);
      final timers = clock.timers.length;
      clock.advance(const Duration(seconds: 20));
      bloc.add(const AuthEvent.lock());
      await Future<void>.delayed(Duration.zero);
      expect(clock.timers.length, timers);
      clock.advance(const Duration(seconds: 10));
      bloc.add(const AuthEvent.resume());
      await bloc.stream.firstWhere((s) => s.secretsAccessible && !s.isLocked);
      verify(repository.clearVaultKey).called(greaterThanOrEqualTo(1));
    },
  );

  test('the grace timer locks while still backgrounded', () async {
    final clock = _FakeClock();
    final bloc = await unlockedBlocWithClock(clock);
    bloc.add(const AuthEvent.lock());
    await bloc.stream.firstWhere((s) => s.covered);
    clock.fireTimers();
    await bloc.stream.firstWhere(
      (s) => s.isLocked && !s.secretsAccessible && !s.covered,
    );
    verify(repository.clearVaultKey).called(1);
    bloc.add(const AuthEvent.resume());
    await bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.authenticating,
    );
    await bloc.stream.firstWhere((s) => s.secretsAccessible);
    verify(repository.unlockAccounts).called(2);
  });

  test('a backwards wall-clock jump counts as expired', () async {
    final clock = _FakeClock();
    final bloc = await unlockedBlocWithClock(clock);
    bloc.add(const AuthEvent.lock());
    await bloc.stream.firstWhere((s) => s.covered);
    clock.mono += const Duration(seconds: 1);
    clock.wall = clock.wall.subtract(const Duration(seconds: 5));
    final locked = bloc.stream.firstWhere((s) => s.isLocked);
    final unlockedAgain = bloc.stream.firstWhere(
      (s) => s.secretsAccessible,
    );
    bloc.add(const AuthEvent.resume());
    await locked;
    await unlockedAgain;
    verify(repository.clearVaultKey).called(greaterThanOrEqualTo(1));
  });

  test(
    'a forward wall-clock jump expires even when the monotonic clock is short',
    () async {
      final clock = _FakeClock();
      final bloc = await unlockedBlocWithClock(clock);
      bloc.add(const AuthEvent.lock());
      await bloc.stream.firstWhere((s) => s.covered);
      clock.wall = clock.wall.add(const Duration(seconds: 40));
      final locked = bloc.stream.firstWhere((s) => s.isLocked);
      final unlockedAgain = bloc.stream.firstWhere(
        (s) => s.secretsAccessible,
      );
      bloc.add(const AuthEvent.resume());
      await locked;
      await unlockedAgain;
      verify(repository.clearVaultKey).called(greaterThanOrEqualTo(1));
    },
  );

  test('detached locks immediately instead of covering', () async {
    final clock = _FakeClock();
    final bloc = await unlockedBlocWithClock(clock);
    bloc.add(const AuthEvent.lock(immediate: true));
    await bloc.stream.firstWhere((s) => s.isLocked);
    expect(bloc.state.covered, isFalse);
    expect(bloc.state.secretsAccessible, isFalse);
    verify(repository.clearVaultKey).called(1);
  });

  test('a pause while authenticating locks immediately', () async {
    when(repository.loadSettings).thenAnswer((_) async => lockedSettings);
    final challenge = Completer<bool>();
    when(repository.unlockAccounts).thenAnswer((_) => challenge.future);
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.authenticating,
    );
    bloc.add(const AuthEvent.lock());
    await bloc.stream.firstWhere(
      (s) => s.isLocked && s.status == AuthStatus.loaded,
    );
    expect(bloc.state.covered, isFalse);
    verify(repository.clearVaultKey).called(1);
    challenge.complete(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(bloc.state.secretsAccessible, isFalse);
  });

  test('native suspension expires after five minutes', () async {
    final clock = _FakeClock();
    final bloc = await unlockedBlocWithClock(clock);
    bloc.suspendForNativeInteraction();
    await bloc.stream.firstWhere((s) => s.nativeSuspended);
    expect(bloc.state.secretsAccessible, isTrue);
    clock.advance(const Duration(minutes: 5));
    final locked = bloc.stream.firstWhere((s) => s.isLocked);
    bloc.add(const AuthEvent.resume());
    await locked;
    verify(repository.clearVaultKey).called(greaterThanOrEqualTo(1));
    await bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.authenticating,
    );
    await bloc.stream.firstWhere((s) => s.secretsAccessible);
    verify(repository.unlockAccounts).called(2);
  });

  test('a short native suspension resumes unlocked', () async {
    final clock = _FakeClock();
    final bloc = await unlockedBlocWithClock(clock);
    bloc.suspendForNativeInteraction();
    await bloc.stream.firstWhere((s) => s.nativeSuspended);
    clock.advance(const Duration(minutes: 1));
    bloc.add(const AuthEvent.resume());
    await bloc.stream.firstWhere((s) => !s.nativeSuspended);
    expect(bloc.state.secretsAccessible, isTrue);
    expect(bloc.state.isLocked, isFalse);
    verifyNever(repository.clearVaultKey);
  });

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

  test(
    'useVaultPassword routes the unlock through password recovery',
    () async {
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
      when(repository.unlockAccounts).thenAnswer((_) async => false);
      when(() => repository.recoverWithPassword(any()))
          .thenAnswer((_) async => true);
      when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere((s) => s.errorMessage != null);
      expect(bloc.state.isLocked, isTrue);
      bloc.add(
        AuthEvent.unlock(
          requestPassword: () async => 'Vault123!',
          useVaultPassword: true,
        ),
      );
      await bloc.stream.firstWhere((s) => s.secretsAccessible);
      expect(bloc.state.isLocked, isFalse);
      verify(() => repository.recoverWithPassword(any())).called(1);
      verifyNever(() => repository.unlockWithPassword(any()));
      verify(repository.finalizeAccountUnlock).called(1);
    },
  );

  const passwordSettings = SecuritySettings(
    appLockEnabled: true,
    vaultPasswordEnabled: true,
    screenPrivacyEnabled: true,
    hideCodes: false,
    showNextCode: false,
    themeMode: 'system',
    accentColor: 'emerald',
    deviceAccent: null,
    onboardingComplete: true,
  );

  test(
    'automatic unlock passes the registered requester after a verified challenge',
    () async {
      when(repository.loadSettings).thenAnswer((_) async => passwordSettings);
      when(repository.unlockAccounts).thenAnswer((_) async => false);
      when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
      String? entered;
      when(() => repository.unlockWithPassword(any())).thenAnswer((
        invocation,
      ) async {
        final request =
            invocation.positionalArguments.single as Future<String?> Function();
        entered = await request();
        return entered == 'Vault123!';
      });
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.setPasswordRequester(() async => 'Vault123!');
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere((s) => s.secretsAccessible);
      expect(entered, 'Vault123!');
      verify(() => repository.unlockWithPassword(any())).called(1);
      verifyNever(repository.unlockAccounts);
      verify(repository.finalizeAccountUnlock).called(1);
    },
  );

  test('a cancelled automatic prompt is not repeated on resume', () async {
    when(repository.loadSettings).thenAnswer((_) async => passwordSettings);
    when(repository.unlockAccounts).thenAnswer((_) async => false);
    when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
    var prompts = 0;
    when(() => repository.unlockWithPassword(any())).thenAnswer((
      invocation,
    ) async {
      prompts++;
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      return await request() != null;
    });
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.setPasswordRequester(() async => null);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere((s) => s.status == AuthStatus.authenticating);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(prompts, 1);
    expect(bloc.state.isLocked, isTrue);
    // A cancel is not a failure: the lock screen stays quiet.
    expect(bloc.state.errorMessage, isNull);
    bloc.add(const AuthEvent.resume());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(prompts, 1);
    verify(() => repository.unlockWithPassword(any())).called(1);
  });

  const vaultOnlySettings = SecuritySettings(
    appLockEnabled: false,
    vaultPasswordEnabled: true,
    screenPrivacyEnabled: true,
    hideCodes: false,
    showNextCode: false,
    themeMode: 'system',
    accentColor: 'emerald',
    deviceAccent: null,
    onboardingComplete: true,
  );

  test(
    'a wrong vault password on a vault-only lock reports the failure',
    () async {
      when(repository.loadSettings).thenAnswer((_) async => vaultOnlySettings);
      String? entered;
      when(() => repository.unlockWithPassword(any())).thenAnswer((
        invocation,
      ) async {
        final request =
            invocation.positionalArguments.single as Future<String?> Function();
        entered = await request();
        return entered == 'Vault123!';
      });
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.setPasswordRequester(() async => 'Wrong123!');
      bloc.add(const AuthEvent.load());
      final state = await bloc.stream.firstWhere((s) => s.errorMessage != null);
      expect(entered, 'Wrong123!');
      expect(state.errorMessage, 'Incorrect vault password.');
      expect(state.isLocked, isTrue);
      expect(state.secretsAccessible, isFalse);
      verify(() => repository.unlockWithPassword(any())).called(1);
    },
  );

  test(
    'a cancelled vault-only password prompt leaves the lock screen quiet',
    () async {
      when(repository.loadSettings).thenAnswer((_) async => vaultOnlySettings);
      when(() => repository.unlockWithPassword(any())).thenAnswer((
        invocation,
      ) async {
        final request =
            invocation.positionalArguments.single as Future<String?> Function();
        return await request() != null;
      });
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.setPasswordRequester(() async => null);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticating,
      );
      final state = await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.loaded,
      );
      expect(state.isLocked, isTrue);
      expect(state.errorMessage, isNull);
    },
  );

  test('a failed app-access challenge keeps the generic message', () async {
    when(repository.loadSettings).thenAnswer((_) async => passwordSettings);
    when(() => repository.unlockWithPassword(any()))
        .thenAnswer((_) async => false);
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.setPasswordRequester(() async => 'Vault123!');
    bloc.add(const AuthEvent.load());
    final state = await bloc.stream.firstWhere((s) => s.errorMessage != null);
    expect(state.errorMessage, 'Authentication was not completed.');
    expect(state.isLocked, isTrue);
    verify(() => repository.unlockWithPassword(any())).called(1);
  });

  test(
    'a wrong password through the useVaultPassword path is reported',
    () async {
      when(repository.loadSettings).thenAnswer((_) async => passwordSettings);
      when(() => repository.unlockWithPassword(any())).thenAnswer((
        invocation,
      ) async {
        final request =
            invocation.positionalArguments.single as Future<String?> Function();
        return await request() != null;
      });
      String? entered;
      when(() => repository.recoverWithPassword(any())).thenAnswer((
        invocation,
      ) async {
        final request =
            invocation.positionalArguments.single as Future<String?> Function();
        entered = await request();
        return entered == 'Vault123!';
      });
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.setPasswordRequester(() async => null);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticating,
      );
      await bloc.stream.firstWhere((s) => s.status == AuthStatus.loaded);
      bloc.add(
        AuthEvent.unlock(
          useVaultPassword: true,
          requestPassword: () async => 'Wrong123!',
        ),
      );
      final state = await bloc.stream.firstWhere((s) => s.errorMessage != null);
      expect(entered, 'Wrong123!');
      expect(state.errorMessage, 'Incorrect vault password.');
      verify(() => repository.recoverWithPassword(any())).called(1);
    },
  );

  test('a wrong password after the app PIN is reported', () async {
    when(repository.loadSettings).thenAnswer((_) async => passwordSettings);
    when(() => repository.unlockWithPassword(any()))
        .thenAnswer((_) async => false);
    String? entered;
    when(() => repository.unlockWithPassword(any(), usePin: true)).thenAnswer((
      invocation,
    ) async {
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      entered = await request();
      return entered == 'Vault123!';
    });
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.setPasswordRequester(() async => null);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere(
      (s) => s.status == AuthStatus.authenticating,
    );
    await bloc.stream.firstWhere((s) => s.status == AuthStatus.loaded);
    bloc.add(
      AuthEvent.unlock(
        usePin: true,
        requestPassword: () async => 'Wrong123!',
      ),
    );
    final state = await bloc.stream.firstWhere((s) => s.errorMessage != null);
    expect(entered, 'Wrong123!');
    expect(state.errorMessage, 'Incorrect vault password.');
    verify(() => repository.unlockWithPassword(any(), usePin: true)).called(1);
  });

  test('a real background lock allows one new prompt on resume', () async {
    when(repository.loadSettings).thenAnswer((_) async => passwordSettings);
    when(repository.unlockAccounts).thenAnswer((_) async => false);
    when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
    var prompts = 0;
    when(() => repository.unlockWithPassword(any())).thenAnswer((
      invocation,
    ) async {
      prompts++;
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      return await request() != null;
    });
    final bloc = AuthBloc(repository);
    addTearDown(bloc.close);
    bloc.setPasswordRequester(() async => null);
    bloc.add(const AuthEvent.load());
    await bloc.stream.firstWhere((s) => s.status == AuthStatus.authenticating);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(prompts, 1);
    bloc.add(const AuthEvent.lock());
    await Future<void>.delayed(const Duration(milliseconds: 10));
    bloc.add(const AuthEvent.resume());
    await bloc.stream.firstWhere((s) => s.status == AuthStatus.authenticating);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(prompts, 2);
    verify(() => repository.unlockWithPassword(any())).called(2);
  });

  test(
    'the unlock button still prompts after a cancelled automatic unlock',
    () async {
      when(repository.loadSettings).thenAnswer((_) async => passwordSettings);
      when(repository.unlockAccounts).thenAnswer((_) async => false);
      when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
      var prompts = 0;
      when(() => repository.unlockWithPassword(any())).thenAnswer((
        invocation,
      ) async {
        prompts++;
        final request =
            invocation.positionalArguments.single as Future<String?> Function();
        return await request() != null;
      });
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.setPasswordRequester(() async => null);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticating,
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(prompts, 1);
      bloc.add(const AuthEvent.unlock());
      await bloc.stream.firstWhere(
        (s) => s.status == AuthStatus.authenticating,
      );
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(prompts, 2);
    },
  );

  group('orphaned vault', () {
    SecuritySettings orphanedSettings({bool orphaned = true}) =>
        SecuritySettings(
          appLockEnabled: orphaned,
          vaultPasswordEnabled: orphaned,
          screenPrivacyEnabled: true,
          hideCodes: false,
          showNextCode: false,
          themeMode: 'dark',
          accentColor: 'emerald',
          deviceAccent: null,
          onboardingComplete: orphaned,
          localeCode: 'ne',
          vaultOrphaned: orphaned,
        );

    test('does not auto-unlock and exposes the reset state', () async {
      when(repository.loadSettings).thenAnswer(
        (_) async => orphanedSettings(),
      );
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      final state = await bloc.stream.firstWhere((s) => s.vaultMissing);
      await Future<void>.delayed(Duration.zero);
      expect(state.isLocked, isTrue);
      expect(state.secretsAccessible, isFalse);
      expect(state.errorMessage, AuthBloc.vaultMissingMessage);
      verifyNever(repository.unlockAccounts);
      verifyNever(() => repository.unlockWithPassword(any()));
    });

    test('rejects unlock events while the vault is missing', () async {
      when(repository.loadSettings).thenAnswer(
        (_) async => orphanedSettings(),
      );
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere((s) => s.vaultMissing);
      bloc.add(const AuthEvent.unlock());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.isLocked, isTrue);
      verifyNever(repository.unlockAccounts);
    });

    test('resetVault ends in onboarding and keeps appearance', () async {
      var orphaned = true;
      when(repository.loadSettings).thenAnswer(
        (_) async => orphanedSettings(orphaned: orphaned),
      );
      when(repository.resetOrphanedVault).thenAnswer((_) async {
        orphaned = false;
      });
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere((s) => s.vaultMissing);

      bloc.add(const AuthEvent.resetVault());
      final state = await bloc.stream.firstWhere(
        (s) => !s.vaultMissing && !s.onboardingComplete,
      );

      expect(state.appLockEnabled, isFalse);
      expect(state.vaultPasswordEnabled, isFalse);
      expect(state.isLocked, isFalse);
      expect(state.secretsAccessible, isTrue);
      verify(repository.resetOrphanedVault).called(1);
      verifyNever(repository.unlockAccounts);
    });

    test('a failed reset keeps the lock screen with an error', () async {
      when(repository.loadSettings).thenAnswer(
        (_) async => orphanedSettings(),
      );
      when(repository.resetOrphanedVault).thenThrow(
        StateError('The encrypted database is still present.'),
      );
      final bloc = AuthBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const AuthEvent.load());
      await bloc.stream.firstWhere((s) => s.vaultMissing);

      bloc.add(const AuthEvent.resetVault());
      final state = await bloc.stream.firstWhere(
        (s) =>
            s.status == AuthStatus.loaded &&
            s.errorMessage == 'Security settings could not be updated.',
      );

      expect(state.vaultMissing, isTrue);
      expect(state.isLocked, isTrue);
      expect(state.secretsAccessible, isFalse);
    });
  });
}
