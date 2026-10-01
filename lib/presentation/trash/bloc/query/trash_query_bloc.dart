import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TrashQueryBloc extends Bloc<TrashQueryEvent, TrashQueryState> {
  TrashQueryBloc(this._repository) : super(const TrashQueryState()) {
    on<TrashQueryLoad>(_load);
    on<TrashQueryRefresh>(_load);
  }
  final AuthenticatorRepository _repository;

  Future<void> _load(
    TrashQueryEvent event,
    Emitter<TrashQueryState> emit,
  ) async {
    emit(state.copyWith(status: TrashQueryStatus.loading));
    try {
      final accounts = await _repository.loadTrashedAccounts();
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
}
