import 'package:freezed_annotation/freezed_annotation.dart';
part 'tag_mutation_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class TagMutationEvent with _$TagMutationEvent {
  const factory TagMutationEvent.create(String name) = TagMutationCreate;
  const factory TagMutationEvent.assign({
    required String accountId,
    required List<String> tags,
  }) = TagMutationAssign;
  const factory TagMutationEvent.reset() = TagMutationReset;
}
