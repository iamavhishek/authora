import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

SecurityMutationState _inProgress(SecurityMutationOperation operation) =>
    SecurityMutationState(
      status: SecurityMutationStatus.inProgress,
      operation: operation,
    );

SecurityMutationState _success(
  SecurityMutationOperation operation, {
  String? message,
}) => SecurityMutationState(
  status: SecurityMutationStatus.success,
  operation: operation,
  message: message,
);

SecurityMutationState _failure(
  SecurityMutationOperation operation,
  String message,
) => SecurityMutationState(
  status: SecurityMutationStatus.failure,
  operation: operation,
  message: message,
);

void main() {
  late _MockSecurityRepository repository;
  late Future<String?> Function() requestPassword;
  setUp(() => repository = _MockSecurityRepository());

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'persists grid preference without authentication',
    setUp: () =>
        when(() => repository.setGridViewEnabled(true))
            .thenAnswer((_) async {}),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setGridView(true)),
    expect: () => [
      _inProgress(SecurityMutationOperation.gridView),
      _success(SecurityMutationOperation.gridView),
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
        _inProgress(SecurityMutationOperation.accountName),
        outcome == 'success'
            ? _success(SecurityMutationOperation.accountName)
            : _failure(
                SecurityMutationOperation.accountName,
                outcome == 'unavailable'
                    ? 'Set up a screen lock or biometrics first.'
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
      _inProgress(SecurityMutationOperation.accountName),
      _success(SecurityMutationOperation.accountName),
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
        _inProgress(SecurityMutationOperation.copyWhenHidden),
        outcome == 'success'
            ? _success(SecurityMutationOperation.copyWhenHidden)
            : _failure(
                SecurityMutationOperation.copyWhenHidden,
                outcome == 'unavailable'
                    ? 'Set up a screen lock or biometrics first.'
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
      _inProgress(SecurityMutationOperation.copyWhenHidden),
      _success(SecurityMutationOperation.copyWhenHidden),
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
        _inProgress(SecurityMutationOperation.tapToCopy),
        outcome == 'success'
            ? _success(SecurityMutationOperation.tapToCopy)
            : _failure(
                SecurityMutationOperation.tapToCopy,
                outcome == 'unavailable'
                    ? 'Set up a screen lock or biometrics first.'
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
      _inProgress(SecurityMutationOperation.tapToCopy),
      _success(SecurityMutationOperation.tapToCopy),
    ],
    verify: (_) {
      verify(() => repository.setTapToCopyEnabled(false)).called(1);
      verifyNever(repository.authenticate);
    },
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'provisions the vault password and completes onboarding',
    setUp: () {
      requestPassword = () async => 'vault-password';
      when(() => repository.setupVaultPassword(requestPassword))
          .thenAnswer((_) async => true);
      when(repository.isVaultReady).thenAnswer((_) async => true);
      when(repository.setOnboardingComplete).thenAnswer((_) async {});
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(
      SecurityMutationEvent.createVaultPassword(
        requestPassword: requestPassword,
      ),
    ),
    expect: () => [
      _inProgress(SecurityMutationOperation.vaultSetup),
      _success(
        SecurityMutationOperation.vaultSetup,
        message: 'Onboarding complete',
      ),
    ],
    verify: (_) {
      verify(() => repository.setupVaultPassword(requestPassword)).called(1);
      verify(repository.isVaultReady).called(1);
      verify(repository.setOnboardingComplete).called(1);
    },
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'a cancelled vault password setup returns to idle without an error',
    setUp: () {
      requestPassword = () async => null;
      when(() => repository.setupVaultPassword(requestPassword))
          .thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(
      SecurityMutationEvent.createVaultPassword(
        requestPassword: requestPassword,
      ),
    ),
    expect: () => [
      _inProgress(SecurityMutationOperation.vaultSetup),
      const SecurityMutationState(
        operation: SecurityMutationOperation.vaultSetup,
      ),
    ],
    verify: (_) {
      verify(() => repository.setupVaultPassword(requestPassword)).called(1);
      verifyNever(repository.isVaultReady);
      verifyNever(repository.setOnboardingComplete);
    },
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'a vault that never becomes ready fails without completing onboarding',
    setUp: () {
      requestPassword = () async => 'vault-password';
      when(() => repository.setupVaultPassword(requestPassword))
          .thenAnswer((_) async => true);
      when(repository.isVaultReady).thenAnswer((_) async => false);
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(
      SecurityMutationEvent.createVaultPassword(
        requestPassword: requestPassword,
      ),
    ),
    expect: () => [
      _inProgress(SecurityMutationOperation.vaultSetup),
      _failure(
        SecurityMutationOperation.vaultSetup,
        'Security settings could not be updated.',
      ),
    ],
    verify: (_) => verifyNever(repository.setOnboardingComplete),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'a thrown vault password setup ends in the generic failure',
    setUp: () {
      requestPassword = () async => 'vault-password';
      when(() => repository.setupVaultPassword(requestPassword))
          .thenThrow(StateError('vault failed'));
    },
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(
      SecurityMutationEvent.createVaultPassword(
        requestPassword: requestPassword,
      ),
    ),
    expect: () => [
      _inProgress(SecurityMutationOperation.vaultSetup),
      _failure(
        SecurityMutationOperation.vaultSetup,
        'Security settings could not be updated.',
      ),
    ],
    verify: (_) {
      verify(() => repository.setupVaultPassword(requestPassword)).called(1);
      verifyNever(repository.isVaultReady);
      verifyNever(repository.setOnboardingComplete);
    },
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'switches to biometrics and reports success',
    setUp: () =>
        when(repository.switchToBiometrics).thenAnswer((_) async => true),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setBiometrics(true)),
    expect: () => [
      _inProgress(SecurityMutationOperation.biometrics),
      _success(SecurityMutationOperation.biometrics),
    ],
    verify: (_) => verify(repository.switchToBiometrics).called(1),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'disables biometrics and reports success',
    setUp: () =>
        when(repository.disableBiometrics).thenAnswer((_) async => true),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setBiometrics(false)),
    expect: () => [
      _inProgress(SecurityMutationOperation.biometrics),
      _success(SecurityMutationOperation.biometrics),
    ],
    verify: (_) => verify(repository.disableBiometrics).called(1),
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'a refused biometric switch ends in failure without a saved change',
    setUp: () =>
        when(repository.switchToBiometrics).thenAnswer((_) async => false),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setBiometrics(true)),
    expect: () => [
      _inProgress(SecurityMutationOperation.biometrics),
      _failure(
        SecurityMutationOperation.biometrics,
        'Biometric authentication could not be updated.',
      ),
    ],
  );

  blocTest<SecurityMutationBloc, SecurityMutationState>(
    'a thrown biometric switch ends in the generic failure',
    setUp: () =>
        when(repository.disableBiometrics).thenThrow(StateError('failed')),
    build: () => SecurityMutationBloc(repository),
    act: (bloc) => bloc.add(const SecurityMutationEvent.setBiometrics(false)),
    expect: () => [
      _inProgress(SecurityMutationOperation.biometrics),
      _failure(
        SecurityMutationOperation.biometrics,
        'Security settings could not be updated.',
      ),
    ],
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
      _inProgress(SecurityMutationOperation.appLock),
      _failure(
        SecurityMutationOperation.appLock,
        'Authenticate to enable app lock.',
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
      _inProgress(SecurityMutationOperation.appLock),
      _failure(
        SecurityMutationOperation.appLock,
        'Authenticate to disable app lock.',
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
      _inProgress(SecurityMutationOperation.appLock),
      _failure(
        SecurityMutationOperation.appLock,
        'Set up a screen lock or biometrics first.',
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
      _inProgress(SecurityMutationOperation.screenPrivacy),
      _success(
        SecurityMutationOperation.screenPrivacy,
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
      _inProgress(SecurityMutationOperation.screenPrivacy),
      _failure(
        SecurityMutationOperation.screenPrivacy,
        'Authenticate to disable screen privacy.',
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
      _inProgress(SecurityMutationOperation.codesHidden),
      _success(
        SecurityMutationOperation.codesHidden,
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
      _inProgress(SecurityMutationOperation.codesHidden),
      _failure(
        SecurityMutationOperation.codesHidden,
        'Authenticate to show verification codes.',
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
      _inProgress(SecurityMutationOperation.nextCode),
      _success(
        SecurityMutationOperation.nextCode,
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
      _inProgress(SecurityMutationOperation.nextCode),
      _failure(
        SecurityMutationOperation.nextCode,
        'Authenticate to show the next code.',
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
      _inProgress(SecurityMutationOperation.theme),
      _success(SecurityMutationOperation.theme),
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
      _inProgress(SecurityMutationOperation.accent),
      _success(SecurityMutationOperation.accent),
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
      _inProgress(SecurityMutationOperation.locale),
      _success(SecurityMutationOperation.locale),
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
    required SecurityMutationOperation operation,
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
          _inProgress(operation),
          _failure(operation, message),
        ],
        verify: (_) => verifyNotSaved(),
      );
    }
  }

  expectAuthExceptions(
    name: 'enabling app lock',
    event: const SecurityMutationEvent.setAppLock(true),
    operation: SecurityMutationOperation.appLock,
    message: 'Authenticate to enable app lock.',
    configure: configureAppLockChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setAppLockEnabled(any())),
  );
  expectAuthExceptions(
    name: 'disabling app lock',
    event: const SecurityMutationEvent.setAppLock(false),
    operation: SecurityMutationOperation.appLock,
    message: 'Authenticate to disable app lock.',
    configure: configureAppLockChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setAppLockEnabled(any())),
  );
  expectAuthExceptions(
    name: 'disabling screen privacy',
    event: const SecurityMutationEvent.setScreenPrivacy(false),
    operation: SecurityMutationOperation.screenPrivacy,
    message: 'Authenticate to disable screen privacy.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setScreenPrivacyEnabled(false)),
  );
  expectAuthExceptions(
    name: 'showing verification codes',
    event: const SecurityMutationEvent.setCodesHidden(false),
    operation: SecurityMutationOperation.codesHidden,
    message: 'Authenticate to show verification codes.',
    configure: configureStandardChallenge,
    verifyNotSaved: () => verifyNever(() => repository.setCodesHidden(false)),
  );
  expectAuthExceptions(
    name: 'showing the next code',
    event: const SecurityMutationEvent.setNextCodeShown(true),
    operation: SecurityMutationOperation.nextCode,
    message: 'Authenticate to show the next code.',
    configure: configureStandardChallenge,
    verifyNotSaved: () => verifyNever(() => repository.setNextCodeShown(true)),
  );
  expectAuthExceptions(
    name: 'copying hidden codes',
    event: const SecurityMutationEvent.setCopyWhenHidden(true),
    operation: SecurityMutationOperation.copyWhenHidden,
    message: 'Authenticate to enable copying hidden codes.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setCopyWhenHiddenEnabled(true)),
  );
  expectAuthExceptions(
    name: 'tap to copy',
    event: const SecurityMutationEvent.setTapToCopy(true),
    operation: SecurityMutationOperation.tapToCopy,
    message: 'Authenticate to enable tap to copy.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setTapToCopyEnabled(true)),
  );
  expectAuthExceptions(
    name: 'showing account names',
    event: const SecurityMutationEvent.setAccountNameShown(true),
    operation: SecurityMutationOperation.accountName,
    message: 'Authenticate to show account names.',
    configure: configureStandardChallenge,
    verifyNotSaved: () =>
        verifyNever(() => repository.setAccountNameShown(true)),
  );
}
