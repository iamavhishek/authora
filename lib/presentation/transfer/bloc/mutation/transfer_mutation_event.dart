import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_mutation_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class TransferMutationEvent with _$TransferMutationEvent {
  const factory TransferMutationEvent.export(
    TransferFormat format, {
    @Default(false) bool demo,
    Future<String?> Function()? requestPassword,
  }) = TransferMutationExport;
  const factory TransferMutationEvent.confirmImport() =
      TransferMutationConfirmImport;
  const factory TransferMutationEvent.reset() = TransferMutationReset;
}
