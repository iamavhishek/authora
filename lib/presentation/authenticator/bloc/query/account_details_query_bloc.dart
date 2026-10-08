import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/domain/models/account_editor_details.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AccountDetailsRequested {
  const AccountDetailsRequested(this.id);
  final String id;
}

enum AccountDetailsStatus { loading, loaded, failure }

class AccountDetailsQueryState {
  const AccountDetailsQueryState({
    this.status = AccountDetailsStatus.loading,
    this.details,
  });
  final AccountDetailsStatus status;
  final AccountEditorDetails? details;
}

class AccountDetailsQueryBloc
    extends Bloc<AccountDetailsRequested, AccountDetailsQueryState> {
  AccountDetailsQueryBloc(this._repository)
    : super(const AccountDetailsQueryState()) {
    on<AccountDetailsRequested>((event, emit) async {
      emit(const AccountDetailsQueryState());
      try {
        final accounts = await _repository.loadAccounts();
        if (emit.isDone || _closing) return;
        final account = accounts
            .where((account) => account.id == event.id)
            .firstOrNull;
        if (account == null) {
          emit(
            const AccountDetailsQueryState(
              status: AccountDetailsStatus.failure,
            ),
          );
          return;
        }
        emit(
          AccountDetailsQueryState(
            status: AccountDetailsStatus.loaded,
            details: AccountEditorDetails.fromAccount(account),
          ),
        );
      } on Exception {
        if (!emit.isDone && !_closing) {
          emit(
            const AccountDetailsQueryState(
              status: AccountDetailsStatus.failure,
            ),
          );
        }
      }
    });
  }
  final AuthenticatorRepository _repository;
  bool _closing = false;

  @override
  Future<void> close() {
    _closing = true;
    return super.close();
  }
}
