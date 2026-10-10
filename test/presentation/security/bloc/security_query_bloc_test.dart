import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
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
    when(
      () => repository.setScreenPrivacyEnabled(true),
    ).thenAnswer((_) async {});
  });

  blocTest<SecurityQueryBloc, SecurityQueryState>(
    'revokes secret access in the background even when app lock is off',
    build: () => SecurityQueryBloc(repository),
    act: (bloc) async {
      bloc.add(const SecurityQueryEvent.load());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const SecurityQueryEvent.lock());
      await Future<void>.delayed(const Duration(milliseconds: 10));
      bloc.add(const SecurityQueryEvent.resume());
    },
    expect: () => [
      const SecurityQueryState(status: SecurityQueryStatus.loading),
      const SecurityQueryState(
        status: SecurityQueryStatus.loaded,
        secretsAccessible: true,
      ),
      const SecurityQueryState(status: SecurityQueryStatus.loaded),
      const SecurityQueryState(
        status: SecurityQueryStatus.loaded,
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
        final bloc = SecurityQueryBloc(repository);
        addTearDown(bloc.close);
        bloc.add(const SecurityQueryEvent.load());
        await bloc.stream.firstWhere((s) => s.secretsAccessible);
        verify(repository.unlockAccounts).called(1);
        verifyNever(() => repository.unlockWithPassword(any()));
        bloc.add(const SecurityQueryEvent.lock());
        await bloc.stream.firstWhere((s) => s.isLocked);
        bloc.add(const SecurityQueryEvent.resume());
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
      final bloc = SecurityQueryBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const SecurityQueryEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == SecurityQueryStatus.authenticating,
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.status, SecurityQueryStatus.authenticating);
      started!();
      expect(bloc.state.status, SecurityQueryStatus.decrypting);
      expect(bloc.state.secretsAccessible, isFalse);
      bloc.add(const SecurityQueryEvent.lock());
      await bloc.stream.firstWhere(
        (s) => s.status == SecurityQueryStatus.loaded,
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
    final bloc = SecurityQueryBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const SecurityQueryEvent.load());
    await bloc.stream.firstWhere((s) => s.secretsAccessible);
    bloc.suspendForNativeInteraction();
    await bloc.stream.firstWhere((s) => !s.secretsAccessible);
    expect(bloc.state.isLocked, isFalse);
    bloc.add(const SecurityQueryEvent.resume());
    await bloc.stream.firstWhere((s) => s.secretsAccessible);
    expect(bloc.state.isLocked, isFalse);
    verify(repository.unlockAccounts).called(1);
  });

  test('background during startup never starts authentication', () async {
    final settings = Completer<SecuritySettings>();
    when(repository.loadSettings).thenAnswer((_) => settings.future);
    final bloc = SecurityQueryBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const SecurityQueryEvent.load());
    await bloc.stream.firstWhere(
      (s) => s.status == SecurityQueryStatus.loading,
    );
    bloc.add(const SecurityQueryEvent.lock());
    await Future<void>.delayed(Duration.zero);
    settings.complete(lockedSettings);
    await bloc.stream.firstWhere((s) => s.status == SecurityQueryStatus.loaded);
    expect(bloc.state.isLocked, isTrue);
    expect(bloc.state.secretsAccessible, isFalse);
    verifyNever(repository.unlockAccounts);
  });

  test('resume during settings loading does not expose secrets', () async {
    final settings = Completer<SecuritySettings>();
    when(repository.loadSettings).thenAnswer((_) => settings.future);
    when(repository.unlockAccounts).thenAnswer((_) async => false);
    final bloc = SecurityQueryBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const SecurityQueryEvent.load());
    await bloc.stream.firstWhere(
      (s) => s.status == SecurityQueryStatus.loading,
    );
    bloc.add(const SecurityQueryEvent.resume());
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
      final bloc = SecurityQueryBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const SecurityQueryEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == SecurityQueryStatus.authenticating,
      );
      bloc.add(const SecurityQueryEvent.lock());
      await bloc.stream.firstWhere(
        (s) => s.status == SecurityQueryStatus.loaded,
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
    final bloc = SecurityQueryBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const SecurityQueryEvent.load());
    await bloc.stream.firstWhere((s) => s.errorMessage != null);
    bloc.add(const SecurityQueryEvent.refresh());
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
    final bloc = SecurityQueryBloc(repository);
    addTearDown(bloc.close);
    bloc.add(const SecurityQueryEvent.load());
    await started.future;
    bloc.add(const SecurityQueryEvent.lock());
    await bloc.stream.firstWhere((s) => s.status == SecurityQueryStatus.loaded);
    migration.complete();
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(bloc.state.isLocked, isTrue);
    expect(bloc.state.secretsAccessible, isFalse);
    verify(repository.clearVaultKey).called(greaterThanOrEqualTo(1));
  });
}
