import 'package:auth_app/data/repositories/tag_repository.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_event.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TagMutationBloc extends Bloc<TagMutationEvent, TagMutationState> {
  TagMutationBloc(this._repository) : super(const TagMutationState()) {
    on<TagMutationCreate>((event, emit) => _mutate(emit, create: event.name));
    on<TagMutationAssign>(
      (event, emit) =>
          _mutate(emit, accountId: event.accountId, tags: event.tags),
    );
    on<TagMutationReset>((event, emit) {
      _epoch++;
      _busy = false;
      emit(const TagMutationState());
    });
  }
  final TagRepository _repository;
  int _epoch = 0;
  bool _busy = false;
  Future<void> _mutate(
    Emitter<TagMutationState> emit, {
    String? create,
    String? accountId,
    List<String>? tags,
  }) async {
    if (_busy) return;
    _busy = true;
    final epoch = _epoch;
    emit(const TagMutationState(status: TagMutationStatus.inProgress));
    try {
      String? created;
      if (create != null) {
        created = await _repository.createTag(create);
      } else {
        await _repository.assignTags(accountId!, tags!);
      }
      if (epoch == _epoch && !emit.isDone) {
        emit(
          TagMutationState(
            status: TagMutationStatus.success,
            createdTag: created,
            accountId: accountId,
          ),
        );
      }
    } catch (_) {
      if (epoch == _epoch && !emit.isDone) {
        emit(const TagMutationState(status: TagMutationStatus.failure));
      }
    } finally {
      if (epoch == _epoch) _busy = false;
    }
  }
}
