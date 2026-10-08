import 'package:auth_app/data/repositories/account_transfer_repository.dart';
import 'package:auth_app/domain/models/account_summary.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AccountTransferEvent {
  const AccountTransferEvent();
}

class ExportAccounts extends AccountTransferEvent {
  const ExportAccounts(this.format, {this.demo = false});
  final TransferFormat format;
  final bool demo;
}

class PreviewImport extends AccountTransferEvent {
  const PreviewImport();
}

class ConfirmImport extends AccountTransferEvent {
  const ConfirmImport();
}

class CancelTransfer extends AccountTransferEvent {
  const CancelTransfer();
}

enum TransferStatus { idle, busy, preview, success, error }

class AccountTransferState {
  const AccountTransferState({
    this.status = TransferStatus.idle,
    this.preview = const [],
    this.message,
    this.didImport = false,
    this.added = 0,
    this.skipped = 0,
  });
  final TransferStatus status;
  final List<AccountSummary> preview;
  final String? message;
  final bool didImport;
  final int added;
  final int skipped;
}

class AccountTransferBloc
    extends Bloc<AccountTransferEvent, AccountTransferState> {
  AccountTransferBloc(this.repository) : super(const AccountTransferState()) {
    on<ExportAccounts>(
      (event, emit) => _run(emit, (active) async {
        _pending = null;
        final saved = await repository.export(
          event.format,
          demo: event.demo,
          isActive: active,
        );
        return AccountTransferState(
          status: saved ? TransferStatus.success : TransferStatus.idle,
          message: saved
              ? (event.demo
                    ? 'Demo saved. Replace the example data before importing.'
                    : 'Export saved. Keep this file private.')
              : null,
        );
      }),
    );
    on<PreviewImport>(
      (event, emit) => _run(emit, (active) async {
        _pending = null;
        final backup = await repository.preview(isActive: active);
        if (backup == null) return const AccountTransferState();
        if (active()) _pending = backup;
        return AccountTransferState(
          status: TransferStatus.preview,
          preview: List.unmodifiable(
            backup.accounts.map(AccountSummary.fromAccount),
          ),
        );
      }),
    );
    on<ConfirmImport>(
      (event, emit) => _run(emit, (active) async {
        final backup = _pending;
        _pending = null;
        if (backup == null) return const AccountTransferState();
        final result = await repository.import(backup, isActive: active);
        if (result == null) return const AccountTransferState();
        return AccountTransferState(
          status: TransferStatus.success,
          didImport: true,
          added: result.added,
          skipped: result.skipped,
          message:
              '${result.added} accounts imported. ${result.skipped} duplicates skipped.',
        );
      }),
    );
    on<CancelTransfer>((event, emit) {
      _generation++;
      _pending = null;
      emit(const AccountTransferState());
    });
  }

  final AccountTransferRepository repository;
  AccountTransfer? _pending;
  int _generation = 0;

  Future<void> _run(
    Emitter<AccountTransferState> emit,
    Future<AccountTransferState> Function(bool Function()) operation,
  ) async {
    if (state.status == TransferStatus.busy) return;
    final generation = ++_generation;
    bool active() => !isClosed && !emit.isDone && generation == _generation;
    emit(const AccountTransferState(status: TransferStatus.busy));
    try {
      final result = await operation(active);
      if (active()) emit(result);
    } catch (error) {
      if (active()) {
        _pending = null;
        emit(
          AccountTransferState(
            status: TransferStatus.error,
            message: error is FormatException ? error.message.toString() : 'Transfer failed. Check file permissions, unlock Tokn and try again.',
          ),
        );
      }
    }
  }

  @override
  Future<void> close() {
    _generation++;
    _pending = null;
    return super.close();
  }
}
