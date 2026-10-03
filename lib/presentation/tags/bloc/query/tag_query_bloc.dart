import 'package:auth_app/data/repositories/tag_repository.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TagQueryBloc extends Bloc<TagQueryEvent, TagQueryState> {
  TagQueryBloc(this._repository) : super(const TagQueryState()) {
    on<TagQueryLoad>(_load);
    on<TagQueryRefresh>(_load);
    on<TagQueryClear>((event, emit) {
      _epoch++;
      emit(const TagQueryState());
    });
  }
  final TagRepository _repository;
  int _epoch = 0;
  Future<void> _load(TagQueryEvent event, Emitter<TagQueryState> emit) async {
    final epoch = ++_epoch;
    emit(state.copyWith(status: TagQueryStatus.loading));
    try {
      final tags = List<String>.of(await _repository.loadTags());
      if (epoch != _epoch || emit.isDone) return;
      tags.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      emit(TagQueryState(status: TagQueryStatus.loaded, tags: tags));
    } catch (_) {
      if (epoch == _epoch && !emit.isDone) {
        emit(state.copyWith(status: TagQueryStatus.error));
      }
    }
  }

  @override
  Future<void> close() {
    _epoch++;
    return super.close();
  }
}
