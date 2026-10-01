import 'package:auth_app/domain/models/enrollment_preview.dart';
import 'package:auth_app/domain/models/generated_code.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_mutation_state.freezed.dart';

enum AuthenticatorMutationStatus { idle, inProgress, success, failure }

@Freezed(toStringOverride: false)
abstract class AuthenticatorMutationState with _$AuthenticatorMutationState {
  const factory AuthenticatorMutationState({
    @Default(AuthenticatorMutationStatus.idle)
    AuthenticatorMutationStatus status,
    String? message,

    /// One-shot HOTP result with an [operationId] so the UI consumes it
    /// exactly once into query state instead of replaying generic success.
    GeneratedCode? hotpCode,
    @Default(0) int operationId,

    /// Safe review-screen model. Secrets stay in the BLoC's private draft.
    EnrollmentPreview? preview,

    /// Set when an import needs explicit weak-key confirmation.
    String? weakWarning,
  }) = _AuthenticatorMutationState;
}
