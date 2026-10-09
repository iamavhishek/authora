import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_mutation_state.freezed.dart';

enum TransferMutationStatus { idle, inProgress, success, failure }

@freezed
abstract class TransferMutationState with _$TransferMutationState {
  const factory TransferMutationState({
    @Default(TransferMutationStatus.idle) TransferMutationStatus status,
    String? message,
    @Default(false) bool didImport,
    @Default(0) int added,
    @Default(0) int skipped,
  }) = _TransferMutationState;
}
