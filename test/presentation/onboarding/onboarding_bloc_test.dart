import 'package:authora/presentation/onboarding/bloc/onboarding_bloc.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late OnboardingBloc bloc;

  setUp(() {
    bloc = OnboardingBloc();
    addTearDown(bloc.close);
  });

  test('initial state mirrors the current security operation', () {
    final initial = OnboardingBloc(
      initialSecurity: const SecurityMutationState(
        status: SecurityMutationStatus.inProgress,
        operation: SecurityMutationOperation.vaultSetup,
      ),
    );
    addTearDown(initial.close);
    expect(initial.state.isFinishing, isTrue);
    expect(initial.state.securityBusy, isFalse);
    expect(initial.state.securityMessage, isNull);
  });

  test('page changes clamp to the wizard bounds', () async {
    bloc.add(const OnboardingEvent.pageChanged(10));
    await bloc.stream.firstWhere((s) => s.page == OnboardingBloc.pageCount - 1);
    bloc.add(const OnboardingEvent.pageChanged(-4));
    await bloc.stream.firstWhere((s) => s.page == 0);
  });

  test('vault setup is finishing while blocking settings are busy', () async {
    bloc.add(
      const OnboardingEvent.securityChanged(
        SecurityMutationState(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.vaultSetup,
        ),
      ),
    );
    final finishing = await bloc.stream.firstWhere((s) => s.isFinishing);
    expect(finishing.securityBusy, isFalse);
    expect(finishing.blocked, isTrue);

    bloc.add(
      const OnboardingEvent.securityChanged(
        SecurityMutationState(
          status: SecurityMutationStatus.inProgress,
          operation: SecurityMutationOperation.appLock,
        ),
      ),
    );
    final busy = await bloc.stream.firstWhere((s) => s.securityBusy);
    expect(busy.isFinishing, isFalse);
    expect(busy.blocked, isTrue);
  });

  test(
    'only settings that can block completion are reported as busy',
    () async {
      bloc.add(
        const OnboardingEvent.securityChanged(
          SecurityMutationState(
            status: SecurityMutationStatus.inProgress,
            operation: SecurityMutationOperation.theme,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state.securityBusy, isFalse);

      for (final operation in [
        SecurityMutationOperation.appLock,
        SecurityMutationOperation.biometrics,
      ]) {
        bloc.add(
          OnboardingEvent.securityChanged(
            SecurityMutationState(
              status: SecurityMutationStatus.inProgress,
              operation: operation,
            ),
          ),
        );
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.securityBusy, isTrue);
      }
    },
  );

  test('security failures surface and can be cleared', () async {
    bloc.add(
      const OnboardingEvent.securityChanged(
        SecurityMutationState(
          status: SecurityMutationStatus.failure,
          operation: SecurityMutationOperation.biometrics,
          message: 'Security settings could not be updated.',
        ),
      ),
    );
    final failed = await bloc.stream.firstWhere(
      (s) => s.securityMessage != null,
    );
    expect(failed.securityBusy, isFalse);
    expect(failed.isFinishing, isFalse);

    bloc.add(const OnboardingEvent.clearError());
    await bloc.stream.firstWhere((s) => s.securityMessage == null);
  });

  test('a successful operation clears the failure message', () async {
    bloc.add(
      const OnboardingEvent.securityChanged(
        SecurityMutationState(
          status: SecurityMutationStatus.failure,
          operation: SecurityMutationOperation.vaultSetup,
          message: 'Could not save setup.',
        ),
      ),
    );
    await bloc.stream.firstWhere((s) => s.securityMessage != null);

    bloc.add(
      const OnboardingEvent.securityChanged(
        SecurityMutationState(
          status: SecurityMutationStatus.success,
          operation: SecurityMutationOperation.biometrics,
        ),
      ),
    );
    final cleared = await bloc.stream.firstWhere(
      (s) => s.securityMessage == null,
    );
    expect(cleared.isFinishing, isFalse);
    expect(cleared.blocked, isFalse);
  });

  test(
    'vault setup success stays secured until the gate leaves onboarding',
    () async {
      bloc.add(
        const OnboardingEvent.securityChanged(
          SecurityMutationState(
            status: SecurityMutationStatus.success,
            operation: SecurityMutationOperation.vaultSetup,
          ),
        ),
      );
      final done = await bloc.stream.firstWhere(
        (s) => s.isFinishing && s.securityMessage == null,
      );
      expect(done.isFinishing, isTrue);
      expect(done.blocked, isTrue);
    },
  );
}
