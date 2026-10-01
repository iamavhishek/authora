import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_mutation_state.freezed.dart';

enum SecurityMutationStatus { idle, inProgress, success, failure }

@freezed
abstract class SecurityMutationState with _$SecurityMutationState {
  const factory SecurityMutationState({
    @Default(SecurityMutationStatus.idle) SecurityMutationStatus status,
    String? message,
  }) = _SecurityMutationState;
}
