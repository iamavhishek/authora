import 'package:authora/presentation/onboarding/bloc/onboarding_event.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_state.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Owns the onboarding wizard state. It does not depend on other Blocs: the
/// screen forwards security mutation changes as events.
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc({
    SecurityMutationState initialSecurity = const SecurityMutationState(),
  }) : super(
         OnboardingState(
           isFinishing: _isFinishing(initialSecurity),
           securityBusy: _isBusy(initialSecurity),
           securityMessage:
               initialSecurity.status == SecurityMutationStatus.failure
               ? initialSecurity.message
               : null,
         ),
       ) {
    on<OnboardingPageChanged>(
      (event, emit) => emit(
        state.copyWith(page: event.page.clamp(0, pageCount - 1)),
      ),
    );
    on<OnboardingClearError>(
      (event, emit) => emit(state.copyWith(securityMessage: null)),
    );
    on<OnboardingSecurityChanged>((event, emit) {
      emit(
        state.copyWith(
          isFinishing: _isFinishing(event.state),
          securityBusy: _isBusy(event.state),
          securityMessage: event.state.status == SecurityMutationStatus.failure
              ? event.state.message
              : null,
        ),
      );
    });
  }
  static const pageCount = 3;

  static bool _isFinishing(SecurityMutationState mutation) =>
      mutation.operation == SecurityMutationOperation.vaultSetup &&
      (mutation.status == SecurityMutationStatus.inProgress ||
          mutation.status == SecurityMutationStatus.success);

  static bool _isBusy(SecurityMutationState mutation) =>
      mutation.status == SecurityMutationStatus.inProgress &&
      switch (mutation.operation) {
        SecurityMutationOperation.appLock ||
        SecurityMutationOperation.biometrics => true,
        _ => false,
      };
}
