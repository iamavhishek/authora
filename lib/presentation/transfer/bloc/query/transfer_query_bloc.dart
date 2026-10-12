import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/domain/models/account_summary.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_event.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Read-only side of transfer: previews an import file and exposes only
/// safe [AccountSummary] metadata. The credential-bearing draft is staged
/// in the shared repository for the mutation bloc to consume, so secrets
/// never flow through UI events or bloc state.
class TransferQueryBloc extends Bloc<TransferQueryEvent, TransferQueryState> {
  TransferQueryBloc(this._repository) : super(const TransferQueryState()) {
    on<TransferQueryPreview>(_onPreview);
    on<TransferQueryClear>(_onClear);
  }

  final AccountTransferRepository _repository;
  int _generation = 0;

  Future<void> _onPreview(
    TransferQueryPreview event,
    Emitter<TransferQueryState> emit,
  ) async {
    if (state.status == TransferQueryStatus.loading) return;
    final generation = ++_generation;
    bool active() => !isClosed && !emit.isDone && generation == _generation;
    _repository.clearStagedBackup();
    emit(
      state.copyWith(status: TransferQueryStatus.loading, errorMessage: null),
    );
    try {
      final backup = await _repository.preview(
        isActive: active,
        requestPassword: event.requestPassword,
      );
      if (!active()) return;
      if (backup == null) {
        emit(const TransferQueryState());
        return;
      }
      _repository.stageBackup(backup);
      if (!active()) return;
      emit(
        TransferQueryState(
          status: TransferQueryStatus.loaded,
          preview: List.unmodifiable(
            backup.accounts.map(AccountSummary.fromAccount),
          ),
        ),
      );
    } on FormatException catch (error) {
      if (active()) {
        _repository.clearStagedBackup();
        emit(
          state.copyWith(
            status: TransferQueryStatus.error,
            errorMessage: error.message.toString(),
          ),
        );
      }
    } catch (_) {
      if (active()) {
        _repository.clearStagedBackup();
        emit(
          state.copyWith(
            status: TransferQueryStatus.error,
            errorMessage: 'Transfer failed. Check file permissions, unlock Authora and try again.',
          ),
        );
      }
    }
  }

  void _onClear(TransferQueryClear event, Emitter<TransferQueryState> emit) {
    _generation++;
    _repository.clearStagedBackup();
    emit(const TransferQueryState());
  }

  @override
  Future<void> close() {
    _generation++;
    _repository.clearStagedBackup();
    return super.close();
  }
}
