import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class OnboardingEvent with _$OnboardingEvent {
  const factory OnboardingEvent.pageChanged(int page) = OnboardingPageChanged;
  const factory OnboardingEvent.clearError() = OnboardingClearError;
  const factory OnboardingEvent.securityChanged(SecurityMutationState state) =
      OnboardingSecurityChanged;
}
