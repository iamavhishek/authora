import 'package:auth_app/domain/models/auth_account.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'trash_query_state.freezed.dart';

enum TrashQueryStatus { initial, loading, loaded, error }

@freezed
abstract class TrashQueryState with _$TrashQueryState {
  const factory TrashQueryState({
    @Default(TrashQueryStatus.initial) TrashQueryStatus status,
    @Default([]) List<AuthAccount> accounts,
    String? errorMessage,
  }) = _TrashQueryState;
}
