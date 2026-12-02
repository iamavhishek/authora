import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

void main() {
  late _MockSecurityRepository repository;
  setUp(() => repository = _MockSecurityRepository());

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'persists grid preference without authentication',
    setUp: () =>
        when(() => repository.setGridViewEnabled(true))
            .thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setGridView(true)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(status: SecurityMutationStatus.success),
    ],
    verify: (_) {
      verify(() => repository.setGridViewEnabled(true)).called(1);
      verifyNever(repository.authenticate);
    },
  );

  for (final outcome in ['success', 'cancelled', 'unavailable', 'error']) {
    blocTest<SecurityMutationBloc, SecurityMutationState>(
      'showing account names requires auth: $outcome',
      setUp: () {
        when(repository.canAuthenticate)
            .thenAnswer((_) async => outcome != 'unavailable');
        if (outcome == 'error') {
          when(repository.authenticate).thenThrow(StateError('auth failed'));
        } else {
          when(repository.authenticate)
              .thenAnswer((_) async => outcome == 'success');
        }
        when(() => repository.setAccountNameShown(true))
            .thenAnswer((_) async {});
      },
      build: () => SecurityMutationBloc(repository),
      act: (bloc) =>
          bloc.add(const SecurityMutationEvent.setAccountNameShown(true)),
      expect: () => [
        const SecurityMutationState(status: SecurityMutationStatus.inProgress),
        SecurityMutationState(
          status: outcome == 'success'
              ? SecurityMutationStatus.success
              : SecurityMutationStatus.failure,
          message: outcome == 'success'
              ? null
              : outcome == 'unavailable'
              ? 'Set an app PIN or enroll biometrics first.'
              : 'Authenticate to show account names.',
        ),
      ],
      verify: (_) {
        if (outcome == 'success') {
          verify(() => repository.setAccountNameShown(true)).called(1);
        } else {
          verifyNever(() => repository.setAccountNameShown(any()));
        }
      },
    );
  }
  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'hiding account names needs no authentication',
    setUp: () =>
        when(() => repository.setAccountNameShown(false))
            .thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) =>
        bloc.add(const SecurityMutationEvent.setAccountNameShown(false)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(status: SecurityMutationStatus.success),
    ],
    verify: (_) {
      verify(() => repository.setAccountNameShown(false)).called(1);
      verifyNever(repository.authenticate);
    },
  );

  for (final outcome in ['success', 'cancelled', 'unavailable', 'error']) {
    blocTest<SecurityMutationBloc, SecurityMutationState>(
      'copy when hidden enabling requires auth: $outcome',
      setUp: () {
        when(repository.canAuthenticate)
            .thenAnswer((_) async => outcome != 'unavailable');
        if (outcome == 'error') {
          when(repository.authenticate).thenThrow(StateError('auth failed'));
        } else {
          when(repository.authenticate)
              .thenAnswer((_) async => outcome == 'success');
        }
        when(() => repository.setCopyWhenHiddenEnabled(true))
            .thenAnswer((_) async {});
      },
      build: () => SecurityMutationBloc(repository),
      act: (bloc) =>
          bloc.add(const SecurityMutationEvent.setCopyWhenHidden(true)),
      expect: () => [
        const SecurityMutationState(status: SecurityMutationStatus.inProgress),
        SecurityMutationState(
          status: outcome == 'success'
              ? SecurityMutationStatus.success
              : SecurityMutationStatus.failure,
          message: outcome == 'success'
              ? null
              : outcome == 'unavailable'
              ? 'Set an app PIN or enroll biometrics first.'
              : 'Authenticate to enable copying hidden codes.',
        ),
      ],
      verify: (_) {
        if (outcome == 'success') {
          verify(() => repository.setCopyWhenHiddenEnabled(true)).called(1);
        } else {
          verifyNever(() => repository.setCopyWhenHiddenEnabled(any()));
        }
      },
    );
  }

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'copy when hidden can be disabled without authentication',
    setUp: () =>
        when(() => repository.setCopyWhenHiddenEnabled(false))
            .thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) =>
        bloc.add(const SecurityMutationEvent.setCopyWhenHidden(false)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(status: SecurityMutationStatus.success),
    ],
    verify: (_) {
      verify(() => repository.setCopyWhenHiddenEnabled(false)).called(1);
      verifyNever(repository.authenticate);
    },
  );
  for (final outcome in ['success', 'cancelled', 'unavailable', 'error']) {
    blocTest<SecurityMutationBloc, SecurityMutationState>(
      'tap to copy enabling requires auth: $outcome',
      setUp: () {
        when(repository.canAuthenticate)
            .thenAnswer((_) async => outcome != 'unavailable');
        if (outcome == 'error') {
          when(repository.authenticate).thenThrow(StateError('auth failed'));
        } else {
          when(repository.authenticate)
              .thenAnswer((_) async => outcome == 'success');
        }
        when(() => repository.setTapToCopyEnabled(true))
            .thenAnswer((_) async {});
      },
      build: () => SecurityMutationBloc(repository),
      act: (bloc) => bloc.add(const SecurityMutationEvent.setTapToCopy(true)),
      expect: () => [
        const SecurityMutationState(status: SecurityMutationStatus.inProgress),
        SecurityMutationState(
          status: outcome == 'success'
              ? SecurityMutationStatus.success
              : SecurityMutationStatus.failure,
          message: outcome == 'success'
              ? null
              : outcome == 'unavailable'
              ? 'Set an app PIN or enroll biometrics first.'
              : 'Authenticate to enable tap to copy.',
        ),
      ],
      verify: (_) {
        if (outcome == 'success') {
          verify(() => repository.setTapToCopyEnabled(true)).called(1);
        } else {
          verifyNever(() => repository.setTapToCopyEnabled(any()));
        }
      },
    );
  }

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'tap to copy can be disabled without authentication',
    setUp: () =>
        when(() => repository.setTapToCopyEnabled(false))
            .thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setTapToCopy(false)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(status: SecurityMutationStatus.success),
    ],
    verify: (_) {
      verify(() => repository.setTapToCopyEnabled(false)).called(1);
      verifyNever(repository.authenticate);
    },
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'requires successful authentication before enabling app lock',
    setUp: () {
      when(() => repository.canProtectApp()).thenAnswer((_) async => true);
      when(() => repository.authenticateAppLockChange(true))
          .thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setAppLock(true)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.failure,
        message: 'Authenticate to enable app lock.',
      ),
    ],
    verify: (_) => verifyNever(() => repository.setAppLockEnabled(any())),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'keeps app lock enabled when disabling authentication fails',
    setUp: () {
      when(() => repository.canProtectApp()).thenAnswer((_) async => true);
      when(() => repository.authenticateAppLockChange(false))
          .thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setAppLock(false)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.failure,
        message: 'Authenticate to disable app lock.',
      ),
    ],
    verify: (_) => verifyNever(() => repository.setAppLockEnabled(false)),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'refuses app lock when only a vault password exists',
    setUp: () {
      when(() => repository.canProtectApp()).thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setAppLock(true)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.failure,
        message: 'Set an app PIN or enroll biometrics first.',
      ),
    ],
    verify: (_) {
      verifyNever(() => repository.authenticateAppLockChange(any()));
      verifyNever(() => repository.setAppLockEnabled(any()));
    },
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'authenticates before disabling screen privacy',
    setUp: () {
      when(() => repository.canAuthenticate()).thenAnswer((_) async => true);
      when(() => repository.authenticate()).thenAnswer((_) async => true);
      when(
        () => repository.setScreenPrivacyEnabled(false),
      ).thenAnswer((_) async {});
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) =>
        bloc.add(const SecurityMutationEvent.setScreenPrivacy(false)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.success,
        message: 'Screen privacy disabled',
      ),
    ],
    verify: (_) {
      verify(() => repository.authenticate()).called(1);
      verify(() => repository.setScreenPrivacyEnabled(false)).called(1);
    },
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'keeps screen privacy enabled when authentication fails',
    setUp: () {
      when(() => repository.canAuthenticate()).thenAnswer((_) async => true);
      when(() => repository.authenticate()).thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) =>
        bloc.add(const SecurityMutationEvent.setScreenPrivacy(false)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.failure,
        message: 'Authenticate to disable screen privacy.',
      ),
    ],
    verify: (_) => verifyNever(() => repository.setScreenPrivacyEnabled(false)),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'persists hidden-code preference',
    setUp: () => when(
      () => repository.setCodesHidden(true),
    ).thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setCodesHidden(true)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.success,
        message: 'Verification codes hidden',
      ),
    ],
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'keeps codes hidden when authentication fails',
    setUp: () {
      when(() => repository.canAuthenticate()).thenAnswer((_) async => true);
      when(() => repository.authenticate()).thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setCodesHidden(false)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.failure,
        message: 'Authenticate to show verification codes.',
      ),
    ],
    verify: (_) => verifyNever(() => repository.setCodesHidden(false)),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'persists next-code preview preference',
    setUp: () {
      when(() => repository.canAuthenticate()).thenAnswer((_) async => true);
      when(() => repository.authenticate()).thenAnswer((_) async => true);
      when(
        () => repository.setNextCodeShown(true),
      ).thenAnswer((_) async {});
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setNextCodeShown(true)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.success,
        message: 'Next code preview enabled',
      ),
    ],
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'keeps next-code preview off when authentication fails',
    setUp: () {
      when(() => repository.canAuthenticate()).thenAnswer((_) async => true);
      when(() => repository.authenticate()).thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setNextCodeShown(true)),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.failure,
        message: 'Authenticate to show the next code.',
      ),
    ],
    verify: (_) => verifyNever(() => repository.setNextCodeShown(true)),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'persists theme preference',
    setUp: () => when(
      () => repository.setThemeMode('dark'),
    ).thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(
      const SecurityMutationEvent.setThemeMode('dark'),
    ),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.success,
      ),
    ],
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'persists accent color preference',
    setUp: () => when(
      () => repository.setAccentColor('system'),
    ).thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(
      const SecurityMutationEvent.setAccentColor('system'),
    ),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.success,
      ),
    ],
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'persists locale selection',
    setUp: () => when(
      () => repository.setLocaleCode('ne'),
    ).thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(
      const SecurityMutationEvent.setLocaleCode('ne'),
    ),
    expect: () => [
      const SecurityMutationState(status: SecurityMutationStatus.inProgress),
      const SecurityMutationState(
        status: SecurityMutationStatus.success,
      ),
    ],
    verify: (_) => verify(() => repository.setLocaleCode('ne')).called(1),
  );

  // Every sensitive handler must end in failure (never a stuck inProgress)
  // when the platform challenge throws, with the same message the UI already
  // localizes.
  void configureStandardChallenge(bool capabilityThrows) {
    if (capabilityThrows) {
      when(repository.canAuthenticate)
          .thenThrow(StateError('capability check failed'));
    } else {
      when(repository.canAuthenticate).thenAnswer((_) async => true);
      when(repository.authenticate)
          .thenThrow(StateError('authentication failed'));
    }
  }

  void configureAppLockChallenge(bool capabilityThrows) {
    if (capabilityThrows) {
      when(() => repository.canProtectApp())
          .thenThrow(StateError('capability check failed'));
    } else {
      when(() => repository.canProtectApp()).thenAnswer((_) async => true);
      when(() => repository.authenticateAppLockChange(any()))
          .thenThrow(StateError('authentication failed'));
    }
  }

  void expectAuthExceptions({
    required String name,
    required SecurityMutationEvent event,
    required String message,
    required void Function(bool capabilityThrows) configure,
    required void Function() verifyNotSaved,
  }) {
    for (final capabilityThrows in [true, false]) {
      blocTest<SecurityMutationBloc, SecurityMutationState>(
        '$name ends in failure when '
        '${capabilityThrows ? 'the capability check' : 'authentication'} throws',
        setUp: () => configure(capabilityThrows),
        build: () => SecurityMutationBloc(repository),
        act: (bloc) => bloc.add(event),
        expect: () => [
          const SecurityMutationState(
            status: SecurityMutationStatus.inProgress,
          ),
          SecurityMutationState(
            status: SecurityMutationStatus.failure,
            message: message,
          ),
        ],
        verify: (_) => verifyNotSaved(),
      );
    }
  }

  expectAuthExceptions(
    name: 'enabling app lock',
    event: const SecurityMutationEvent.setAppLock(true),
    message: 'Authenticate to enable app lock.',
    configure: configureAppLockChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setAppLockEnabled(any())),
  );
  expectAuthExceptions(
    name: 'disabling app lock',
    event: const SecurityMutationEvent.setAppLock(false),
    message: 'Authenticate to disable app lock.',
    configure: configureAppLockChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setAppLockEnabled(any())),
  );
  expectAuthExceptions(
    name: 'disabling screen privacy',
    event: const SecurityMutationEvent.setScreenPrivacy(false),
    message: 'Authenticate to disable screen privacy.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setScreenPrivacyEnabled(false)),
  );
  expectAuthExceptions(
    name: 'showing verification codes',
    event: const SecurityMutationEvent.setCodesHidden(false),
    message: 'Authenticate to show verification codes.',
    configure: configureStandardChallenge,
    verifyNotSaved: () => verifyNever(() => repository.setCodesHidden(false)),
  );
  expectAuthExceptions(
    name: 'showing the next code',
    event: const SecurityMutationEvent.setNextCodeShown(true),
    message: 'Authenticate to show the next code.',
    configure: configureStandardChallenge,
    verifyNotSaved: () => verifyNever(() => repository.setNextCodeShown(true)),
  );
  expectAuthExceptions(
    name: 'copying hidden codes',
    event: const SecurityMutationEvent.setCopyWhenHidden(true),
    message: 'Authenticate to enable copying hidden codes.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setCopyWhenHiddenEnabled(true)),
  );
  expectAuthExceptions(
    name: 'tap to copy',
    event: const SecurityMutationEvent.setTapToCopy(true),
    message: 'Authenticate to enable tap to copy.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setTapToCopyEnabled(true)),
  );
  expectAuthExceptions(
    name: 'showing account names',
    event: const SecurityMutationEvent.setAccountNameShown(true),
    message: 'Authenticate to show account names.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setAccountNameShown(true)),
  );
}
