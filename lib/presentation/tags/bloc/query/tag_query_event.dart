import 'package:freezed_annotation/freezed_annotation.dart';
part 'tag_query_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class TagQueryEvent with _$TagQueryEvent {
  const factory TagQueryEvent.load() = TagQueryLoad;
  const factory TagQueryEvent.refresh() = TagQueryRefresh;
  const factory TagQueryEvent.clear() = TagQueryClear;
}
