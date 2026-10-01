import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_mutation_state.freezed.dart';

enum AuthenticatorMutationStatus { idle, inProgress, success, failure }

@freezed
abstract class AuthenticatorMutationState with _$AuthenticatorMutationState {
  const factory AuthenticatorMutationState({
    @Default(AuthenticatorMutationStatus.idle)
    AuthenticatorMutationStatus status,
    String? message,
  }) = _AuthenticatorMutationState;
}
