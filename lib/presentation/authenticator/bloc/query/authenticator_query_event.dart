import 'package:auth_app/domain/models/generated_code.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_query_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class AuthenticatorQueryEvent with _$AuthenticatorQueryEvent {
  const factory AuthenticatorQueryEvent.load() = AuthenticatorQueryLoad;
  const factory AuthenticatorQueryEvent.refresh() = AuthenticatorQueryRefresh;
  const factory AuthenticatorQueryEvent.clear() = AuthenticatorQueryClear;
  const factory AuthenticatorQueryEvent.tick(DateTime now) =
      AuthenticatorQueryTick;
  const factory AuthenticatorQueryEvent.search(String query) =
      AuthenticatorQuerySearch;
  const factory AuthenticatorQueryEvent.setSort(String sort) =
      AuthenticatorQuerySetSort;
  const factory AuthenticatorQueryEvent.filterTag(String? tag) =
      AuthenticatorQueryFilterTag;

  /// Holds a legacy PIN only in memory for the unlocked session.
  /// Cleared on lock/background via [clear].
  const factory AuthenticatorQueryEvent.submitPin({
    required String accountId,
    required String pin,
  }) = AuthenticatorQuerySubmitPin;
  const factory AuthenticatorQueryEvent.clearPin(String accountId) =
      AuthenticatorQueryClearPin;

  /// Consumes a freshly advanced HOTP code into display state so the card
  /// labels the returned `Counter N` value without generating again.
  const factory AuthenticatorQueryEvent.hotpRevealed(GeneratedCode code) =
      AuthenticatorQueryHotpRevealed;
}
