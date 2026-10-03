import 'package:freezed_annotation/freezed_annotation.dart';
part 'tag_mutation_state.freezed.dart';

enum TagMutationStatus { initial, inProgress, success, failure }

@freezed
abstract class TagMutationState with _$TagMutationState {
  const factory TagMutationState({
    @Default(TagMutationStatus.initial) TagMutationStatus status,
    String? createdTag,
    String? accountId,
  }) = _TagMutationState;
}
