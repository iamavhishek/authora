import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

SecuritySettings _settings() => const SecuritySettings(
  appLockEnabled: true,
  vaultPasswordEnabled: true,
  screenPrivacyEnabled: true,
  // Privacy-critical values arrive with the critical snapshot.
  hideCodes: true,
  showAccountName: false,
  // The bloc must ignore these from loadSettings; they load deferred.
  showNextCode: true,
  tapToCopyEnabled: true,
  accountSort: 'nameAsc',
  gridViewEnabled: true,
  themeMode: 'system',
  accentColor: 'emerald',
  deviceAccent: null,
  onboardingComplete: true,
);

SecurityDeferredSettings _deferred() => const SecurityDeferredSettings(
  hideCodes: true,
  showNextCode: true,
  copyWhenHiddenEnabled: true,
  tapToCopyEnabled: true,
  onlineIconsEnabled: true,
  showAccountName: false,
  accountSort: 'nameAsc',
  gridViewEnabled: true,
);

void main() {
  test(
    'loading and refreshing settings never authenticates or releases vault keys',
    () async {
      final repository = _Repository();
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
      when(() => repository.setScreenPrivacyEnabled(true))
          .thenAnswer((_) async {});
      final bloc = SecurityQueryBloc(repository);
      addTearDown(bloc.close);
      bloc.add(const SecurityQueryEvent.load());
      await bloc.stream.firstWhere(
        (s) => s.status == SecurityQueryStatus.loaded,
      );
      bloc.add(const SecurityQueryEvent.refresh());
      await Future<void>.delayed(Duration.zero);
      verifyNever(repository.unlockAccounts);
      verifyNever(repository.authenticate);
      verifyNever(repository.clearVaultKey);
    },
  );

  test('load and refresh never flash privacy defaults or reset deferred '
      'preferences', () async {
    final repository = _Repository();
    when(repository.loadSettings).thenAnswer((_) async => _settings());
    when(repository.loadDeferredSettings).thenAnswer((_) async => _deferred());
    when(() => repository.setScreenPrivacyEnabled(any()))
        .thenAnswer((_) async {});
    final bloc = SecurityQueryBloc(repository);
    addTearDown(bloc.close);
    final states = <SecurityQueryState>[];
    final subscription = bloc.stream.listen(states.add);
    addTearDown(subscription.cancel);

    bloc.add(const SecurityQueryEvent.load());
    await pumpEventQueue();
    expect(bloc.state.status, SecurityQueryStatus.loaded);
    final afterLoad = states.length;

    bloc.add(const SecurityQueryEvent.refresh());
    await pumpEventQueue();
    verify(repository.loadSettings).called(2);
    verify(repository.loadDeferredSettings).called(2);
    // An identical refresh emits nothing (freezed equality), which is the
    // ideal outcome: no flicker state at all.
    expect(bloc.state.status, SecurityQueryStatus.loaded);
    expect(bloc.state.accountSort, 'nameAsc');

    for (final state in states) {
      expect(
        state.hideCodes,
        isTrue,
        reason: 'stored hidden codes must never be emitted as visible',
      );
      expect(
        state.showAccountName,
        isFalse,
        reason: 'a stored hidden account name must never be emitted as shown',
      );
    }

    // Once the deferred values arrive they stay for the rest of the session,
    // including the refresh after a mutation.
    final applied = states.indexWhere(
      (state) => state.accountSort == 'nameAsc',
    );
    expect(applied, isNonNegative, reason: 'deferred settings must load');
    for (final state in states.skip(applied)) {
      expect(state.showNextCode, isTrue);
      expect(state.copyWhenHiddenEnabled, isTrue);
      expect(state.tapToCopyEnabled, isTrue);
      expect(state.onlineIconsEnabled, isTrue);
      expect(state.accountSort, 'nameAsc');
      expect(state.gridViewEnabled, isTrue);
    }
    // Refresh never passes through the loading status, so listeners that need
    // loaded->loaded (the auth refresh) still fire.
    expect(
      states.skip(afterLoad).map((state) => state.status),
      everyElement(SecurityQueryStatus.loaded),
    );
  });

  test(
    'a deferred failure on refresh keeps the previous preferences',
    () async {
      final repository = _Repository();
      var deferredCalls = 0;
      when(repository.loadSettings).thenAnswer((_) async => _settings());
      when(repository.loadDeferredSettings).thenAnswer((_) async {
        deferredCalls++;
        if (deferredCalls > 1) throw StateError('deferred failed');
        return _deferred();
      });
      when(() => repository.setScreenPrivacyEnabled(any()))
          .thenAnswer((_) async {});
      final bloc = SecurityQueryBloc(repository);
      addTearDown(bloc.close);

      bloc.add(const SecurityQueryEvent.load());
      await pumpEventQueue();
      expect(bloc.state.accountSort, 'nameAsc');
      expect(bloc.state.gridViewEnabled, isTrue);

      bloc.add(const SecurityQueryEvent.refresh());
      await pumpEventQueue();

      expect(bloc.state.status, SecurityQueryStatus.loaded);
      expect(bloc.state.hideCodes, isTrue);
      expect(bloc.state.showAccountName, isFalse);
      expect(bloc.state.showNextCode, isTrue);
      expect(bloc.state.copyWhenHiddenEnabled, isTrue);
      expect(bloc.state.tapToCopyEnabled, isTrue);
      expect(bloc.state.onlineIconsEnabled, isTrue);
      expect(bloc.state.accountSort, 'nameAsc');
      expect(bloc.state.gridViewEnabled, isTrue);
    },
  );
}
