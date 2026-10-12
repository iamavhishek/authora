import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_event.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Write-only side of transfer: exports backups and confirms staged
/// imports. State carries only submission status plus safe result counts;
/// the staged draft lives in the shared repository, never in state.
class TransferMutationBloc
    extends Bloc<TransferMutationEvent, TransferMutationState> {
  TransferMutationBloc(this._repository)
    : super(const TransferMutationState()) {
    on<TransferMutationExport>(_onExport);
    on<TransferMutationConfirmImport>(_onConfirmImport);
    on<TransferMutationReset>(_onReset);
  }

  final AccountTransferRepository _repository;
  int _generation = 0;
  bool _busy = false;

  Future<void> _onExport(
    TransferMutationExport event,
    Emitter<TransferMutationState> emit,
  ) async {
    if (_busy) return;
    _busy = true;
    final generation = ++_generation;
    bool active() => !isClosed && !emit.isDone && generation == _generation;
    emit(
      const TransferMutationState(status: TransferMutationStatus.inProgress),
    );
    try {
      final saved = await _repository.export(
        event.format,
        demo: event.demo,
        requestPassword: event.requestPassword,
        isActive: active,
      );
      if (!active()) return;
      if (!saved) {
        emit(const TransferMutationState());
        return;
      }
      emit(
        TransferMutationState(
          status: TransferMutationStatus.success,
          message: event.demo
              ? 'Demo saved. Replace the example data before importing.'
              : 'Export saved. Keep this file private.',
        ),
      );
    } on FormatException catch (error) {
      if (active()) {
        emit(
          TransferMutationState(
            status: TransferMutationStatus.failure,
            message: error.message.toString(),
          ),
        );
      }
    } catch (_) {
      if (active()) {
        emit(
          const TransferMutationState(
            status: TransferMutationStatus.failure,
            message: 'Transfer failed. Check file permissions, unlock Authora and try again.',
          ),
        );
      }
    } finally {
      if (generation == _generation) _busy = false;
    }
  }

  Future<void> _onConfirmImport(
    TransferMutationConfirmImport event,
    Emitter<TransferMutationState> emit,
  ) async {
    if (_busy) return;
    _busy = true;
    final generation = ++_generation;
    bool active() => !isClosed && !emit.isDone && generation == _generation;
    emit(
      const TransferMutationState(status: TransferMutationStatus.inProgress),
    );
    try {
      final backup = _repository.takeStagedBackup();
      if (backup == null) {
        if (active()) emit(const TransferMutationState());
        return;
      }
      final result = await _repository.import(backup, isActive: active);
      if (!active()) return;
      if (result == null) {
        emit(const TransferMutationState());
        return;
      }
      emit(
        TransferMutationState(
          status: TransferMutationStatus.success,
          message:
              '${result.added} accounts imported. ${result.skipped} duplicates skipped.',
          didImport: true,
          added: result.added,
          skipped: result.skipped,
        ),
      );
    } on FormatException catch (error) {
      if (active()) {
        emit(
          TransferMutationState(
            status: TransferMutationStatus.failure,
            message: error.message.toString(),
          ),
        );
      }
    } catch (_) {
      if (active()) {
        emit(
          const TransferMutationState(
            status: TransferMutationStatus.failure,
            message: 'Transfer failed. Check file permissions, unlock Authora and try again.',
          ),
        );
      }
    } finally {
      if (generation == _generation) _busy = false;
    }
  }

  void _onReset(
    TransferMutationReset event,
    Emitter<TransferMutationState> emit,
  ) {
    _generation++;
    _busy = false;
    _repository.clearStagedBackup();
    emit(const TransferMutationState());
  }

  @override
  Future<void> close() {
    _generation++;
    _busy = false;
    _repository.clearStagedBackup();
    return super.close();
  }
}
