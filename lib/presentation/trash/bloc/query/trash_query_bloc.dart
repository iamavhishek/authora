import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TrashQueryBloc extends Bloc<TrashQueryEvent, TrashQueryState> {
  TrashQueryBloc(this._repository) : super(const TrashQueryState()) {
    on<TrashQueryLoad>(_load);
    on<TrashQueryRefresh>(_load);
    on<TrashQueryClear>(_clear);
  }
  final AuthenticatorRepository _repository;
  int _accessEpoch = 0;

  Future<void> _load(
    TrashQueryEvent event,
    Emitter<TrashQueryState> emit,
  ) async {
    emit(state.copyWith(status: TrashQueryStatus.loading));
    try {
      final accessEpoch = _accessEpoch;
      final accounts = await _repository.loadTrashedSummaries();
      if (accessEpoch != _accessEpoch) return;
      emit(
        state.copyWith(
          status: TrashQueryStatus.loaded,
          accounts: accounts,
          errorMessage: null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: TrashQueryStatus.error,
          errorMessage: 'Could not load Trash.',
        ),
      );
    }
  }

  void _clear(TrashQueryClear event, Emitter<TrashQueryState> emit) {
    _accessEpoch++;
    emit(const TrashQueryState());
  }
}
