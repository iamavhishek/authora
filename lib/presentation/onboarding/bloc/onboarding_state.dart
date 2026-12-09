import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_state.freezed.dart';

@freezed
abstract class OnboardingState with _$OnboardingState {
  const OnboardingState._();
  const factory OnboardingState({
    @Default(0) int page,
    @Default(false) bool isFinishing,
    @Default(false) bool securityBusy,
    String? securityMessage,
  }) = _OnboardingState;

  /// Blocks finish/continue while a setting that matters for completion is
  /// being written. Theme/accent/locale writes deliberately do not block.
  bool get blocked => isFinishing || securityBusy;
}
