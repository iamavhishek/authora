import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_mutation_event.freezed.dart';

@freezed
sealed class SecurityMutationEvent with _$SecurityMutationEvent {
  const factory SecurityMutationEvent.setAppLock(bool enabled) =
      SecurityMutationSetAppLock;
  const factory SecurityMutationEvent.setScreenPrivacy(bool enabled) =
      SecurityMutationSetScreenPrivacy;
  const factory SecurityMutationEvent.reset() = SecurityMutationReset;
}
