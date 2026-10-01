import 'package:freezed_annotation/freezed_annotation.dart';

part 'trash_query_event.freezed.dart';

@freezed
sealed class TrashQueryEvent with _$TrashQueryEvent {
  const factory TrashQueryEvent.load() = TrashQueryLoad;
  const factory TrashQueryEvent.refresh() = TrashQueryRefresh;
  const factory TrashQueryEvent.clear() = TrashQueryClear;
}
