import 'package:auth_app/domain/models/account_summary.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_query_state.freezed.dart';

enum TransferQueryStatus { initial, loading, loaded, error }

@freezed
abstract class TransferQueryState with _$TransferQueryState {
  const factory TransferQueryState({
    @Default(TransferQueryStatus.initial) TransferQueryStatus status,
    @Default([]) List<AccountSummary> preview,
    String? errorMessage,
  }) = _TransferQueryState;
}
