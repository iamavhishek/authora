import 'package:freezed_annotation/freezed_annotation.dart';

part 'transfer_query_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class TransferQueryEvent with _$TransferQueryEvent {
  const factory TransferQueryEvent.preview({
    Future<String?> Function()? requestPassword,
  }) = TransferQueryPreview;
  const factory TransferQueryEvent.clear() = TransferQueryClear;
}
