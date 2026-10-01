import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_query_event.freezed.dart';

@freezed
sealed class AuthenticatorQueryEvent with _$AuthenticatorQueryEvent {
  const factory AuthenticatorQueryEvent.load() = AuthenticatorQueryLoad;
  const factory AuthenticatorQueryEvent.refresh() = AuthenticatorQueryRefresh;
  const factory AuthenticatorQueryEvent.clear() = AuthenticatorQueryClear;
  const factory AuthenticatorQueryEvent.tick(DateTime now) =
      AuthenticatorQueryTick;
  const factory AuthenticatorQueryEvent.search(String query) =
      AuthenticatorQuerySearch;
}
