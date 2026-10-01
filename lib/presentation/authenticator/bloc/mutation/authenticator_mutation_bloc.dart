import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/data/repositories/authenticator_repository.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';

class AuthenticatorMutationBloc
    extends Bloc<AuthenticatorMutationEvent, AuthenticatorMutationState> {
  AuthenticatorMutationBloc(this._repository)
    : super(const AuthenticatorMutationState()) {
    on<AuthenticatorMutationAddFromUri>(_onAddFromUri);
    on<AuthenticatorMutationAddManual>(_onAddManual);
    on<AuthenticatorMutationRemove>(_onRemove);
    on<AuthenticatorMutationRestore>(_onRestore);
    on<AuthenticatorMutationPermanentlyDelete>(_onPermanentlyDelete);
    on<AuthenticatorMutationReset>(
      (event, emit) => emit(const AuthenticatorMutationState()),
    );
  }

  final AuthenticatorRepository _repository;

  Future<void> _onAddFromUri(
    AuthenticatorMutationAddFromUri event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(emit, () => _repository.addFromUri(event.uri));

  Future<void> _onAddManual(
    AuthenticatorMutationAddManual event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.addManual(
      issuer: event.issuer,
      label: event.label,
      secret: event.secret,
    ),
  );

  Future<void> _onRemove(
    AuthenticatorMutationRemove event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.remove(event.id),
    successMessage: 'Account moved to Trash.',
  );

  Future<void> _onRestore(
    AuthenticatorMutationRestore event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.restore(event.id),
    successMessage: 'Account restored.',
  );

  Future<void> _onPermanentlyDelete(
    AuthenticatorMutationPermanentlyDelete event,
    Emitter<AuthenticatorMutationState> emit,
  ) => _mutate(
    emit,
    () => _repository.permanentlyDelete(event.id),
    successMessage: 'Account permanently deleted.',
  );

  Future<void> _mutate(
    Emitter<AuthenticatorMutationState> emit,
    Future<void> Function() action, {
    String successMessage = 'Changes saved.',
  }) async {
    emit(
      state.copyWith(
        status: AuthenticatorMutationStatus.inProgress,
        message: null,
      ),
    );
    try {
      await action();
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.success,
          message: successMessage,
        ),
      );
    } on FormatException catch (error) {
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: AuthenticatorMutationStatus.failure,
          message: 'The change could not be saved.',
        ),
      );
    }
  }
}
