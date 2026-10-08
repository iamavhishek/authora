import 'package:auth_app/domain/models/authenticator_config.dart';
import 'package:auth_app/domain/models/hash_algorithm.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_mutation_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class AuthenticatorMutationEvent with _$AuthenticatorMutationEvent {
  const factory AuthenticatorMutationEvent.addFromUri(
    String uri, {
    @Default(false) bool confirmWeak,
  }) = AuthenticatorMutationAddFromUri;
  const factory AuthenticatorMutationEvent.addManualTotp({
    required String issuer,
    required String label,
    required String secret,
    @Default(HashAlgorithm.sha1) HashAlgorithm algorithm,
    @Default(6) int digits,
    @Default(30) int periodSeconds,
    @Default(false) bool confirmWeak,
  }) = AuthenticatorMutationAddManualTotp;
  // Kept for existing callers that only collect issuer/label/secret.
  const factory AuthenticatorMutationEvent.addManual({
    required String issuer,
    required String label,
    required String secret,
  }) = AuthenticatorMutationAddManual;
  const factory AuthenticatorMutationEvent.addManualHotp({
    required String issuer,
    required String label,
    required String secret,
    required int counter,
    @Default(HashAlgorithm.sha1) HashAlgorithm algorithm,
    @Default(6) int digits,
    @Default(false) bool confirmWeak,
  }) = AuthenticatorMutationAddManualHotp;
  const factory AuthenticatorMutationEvent.addManualSteam({
    required String issuer,
    required String label,
    required String sharedSecret,
  }) = AuthenticatorMutationAddManualSteam;
  const factory AuthenticatorMutationEvent.addManualMotp({
    required String issuer,
    required String label,
    required String initSecret,
    String? pin,
  }) = AuthenticatorMutationAddManualMotp;
  const factory AuthenticatorMutationEvent.advanceHotp(String id) =
      AuthenticatorMutationAdvanceHotp;
  const factory AuthenticatorMutationEvent.updateHotpCounter({
    required String id,
    required int counter,
    @Default(false) bool allowBackward,
  }) = AuthenticatorMutationUpdateHotpCounter;
  const factory AuthenticatorMutationEvent.replaceCredential({
    required String id,
    String? secret,
    AuthenticatorConfig? config,
  }) = AuthenticatorMutationReplaceCredential;
  const factory AuthenticatorMutationEvent.setStoredPin({
    required String id,
    required String pin,
  }) = AuthenticatorMutationSetStoredPin;
  const factory AuthenticatorMutationEvent.clearStoredPin(String id) =
      AuthenticatorMutationClearStoredPin;
  const factory AuthenticatorMutationEvent.remove(String id) =
      AuthenticatorMutationRemove;
  const factory AuthenticatorMutationEvent.restore(String id) =
      AuthenticatorMutationRestore;
  const factory AuthenticatorMutationEvent.permanentlyDelete(String id) =
      AuthenticatorMutationPermanentlyDelete;
  const factory AuthenticatorMutationEvent.updateDetails({
    required String id,
    String? issuer,
    String? label,
    List<String>? tags,
    String? notes,
    String? iconSlug,
  }) = AuthenticatorMutationUpdateDetails;
  const factory AuthenticatorMutationEvent.previewEnrollment(
    String uri, {
    @Default([]) List<String> tags,
    @Default('') String notes,
  }) = AuthenticatorMutationPreviewEnrollment;
  const factory AuthenticatorMutationEvent.confirmPreview({
    @Default(false) bool confirmWeak,
  }) = AuthenticatorMutationConfirmPreview;
  const factory AuthenticatorMutationEvent.dismissPreview() =
      AuthenticatorMutationDismissPreview;
  const factory AuthenticatorMutationEvent.reset() = AuthenticatorMutationReset;
}
