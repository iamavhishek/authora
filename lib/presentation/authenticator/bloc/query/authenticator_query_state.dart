import 'package:authora/domain/models/generated_code.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'authenticator_query_state.freezed.dart';

enum AuthenticatorQueryStatus { initial, loading, loaded, error }

@freezed
abstract class AuthenticatorQueryState with _$AuthenticatorQueryState {
  const factory AuthenticatorQueryState({
    @Default(AuthenticatorQueryStatus.initial) AuthenticatorQueryStatus status,
    @Default([]) List<GeneratedCode> codes,
    @Default('') String query,
    String? selectedTag,
    String? errorMessage,
  }) = _AuthenticatorQueryState;
}
