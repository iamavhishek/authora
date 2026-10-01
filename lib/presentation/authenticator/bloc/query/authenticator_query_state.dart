import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:auth_app/domain/models/auth_code.dart';

part 'authenticator_query_state.freezed.dart';

enum AuthenticatorQueryStatus { initial, loading, loaded, error }

@freezed
abstract class AuthenticatorQueryState with _$AuthenticatorQueryState {
  const factory AuthenticatorQueryState({
    @Default(AuthenticatorQueryStatus.initial) AuthenticatorQueryStatus status,
    @Default([]) List<AuthCode> codes,
    @Default(30) int secondsRemaining,
    @Default(1) double progress,
    @Default('') String query,
    String? errorMessage,
  }) = _AuthenticatorQueryState;
}
