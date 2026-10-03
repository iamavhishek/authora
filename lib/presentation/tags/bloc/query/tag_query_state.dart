import 'package:freezed_annotation/freezed_annotation.dart';
part 'tag_query_state.freezed.dart';

enum TagQueryStatus { initial, loading, loaded, error }

@freezed
abstract class TagQueryState with _$TagQueryState {
  const factory TagQueryState({
    @Default(TagQueryStatus.initial) TagQueryStatus status,
    @Default([]) List<String> tags,
  }) = _TagQueryState;
}
