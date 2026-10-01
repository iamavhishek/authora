import 'package:auth_app/domain/models/account_summary.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'trash_query_state.freezed.dart';

enum TrashQueryStatus { initial, loading, loaded, error }

@freezed
abstract class TrashQueryState with _$TrashQueryState {
  const factory TrashQueryState({
    @Default(TrashQueryStatus.initial) TrashQueryStatus status,
    @Default([]) List<AccountSummary> accounts,
    String? errorMessage,
  }) = _TrashQueryState;
}
