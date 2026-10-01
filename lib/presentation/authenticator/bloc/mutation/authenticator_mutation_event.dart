import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_mutation_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class AuthenticatorMutationEvent with _$AuthenticatorMutationEvent {
  const factory AuthenticatorMutationEvent.addFromUri(String uri) =
      AuthenticatorMutationAddFromUri;
  const factory AuthenticatorMutationEvent.addManual({
    required String issuer,
    required String label,
    required String secret,
  }) = AuthenticatorMutationAddManual;
  const factory AuthenticatorMutationEvent.remove(String id) =
      AuthenticatorMutationRemove;
  const factory AuthenticatorMutationEvent.restore(String id) =
      AuthenticatorMutationRestore;
  const factory AuthenticatorMutationEvent.permanentlyDelete(String id) =
      AuthenticatorMutationPermanentlyDelete;
  const factory AuthenticatorMutationEvent.reset() = AuthenticatorMutationReset;
}
