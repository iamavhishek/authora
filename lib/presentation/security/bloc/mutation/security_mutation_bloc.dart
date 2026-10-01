import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';

class SecurityMutationBloc
    extends Bloc<SecurityMutationEvent, SecurityMutationState> {
  SecurityMutationBloc(this._repository)
    : super(const SecurityMutationState()) {
    on<SecurityMutationSetAppLock>(_onSetAppLock);
    on<SecurityMutationSetScreenPrivacy>(_onSetScreenPrivacy);
    on<SecurityMutationReset>(
      (event, emit) => emit(const SecurityMutationState()),
    );
  }
  final SecurityRepository _repository;

  Future<void> _onSetAppLock(
    SecurityMutationSetAppLock event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    if (event.enabled) {
      final available = await _repository.canAuthenticate();
      if (!available) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Set up a device PIN, fingerprint, or Face ID first.',
          ),
        );
        return;
      }
      if (!await _repository.authenticate()) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Authenticate to enable app lock.',
          ),
        );
        return;
      }
    }
    await _save(
      emit,
      () => _repository.setAppLockEnabled(event.enabled),
      event.enabled ? 'App lock enabled' : 'App lock disabled',
    );
  }

  Future<void> _onSetScreenPrivacy(
    SecurityMutationSetScreenPrivacy event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    await _save(
      emit,
      () => _repository.setScreenPrivacyEnabled(event.enabled),
      event.enabled ? 'Screen privacy enabled' : 'Screen privacy disabled',
    );
  }

  Future<void> _save(
    Emitter<SecurityMutationState> emit,
    Future<void> Function() action,
    String successMessage,
  ) async {
    try {
      await action();
      emit(
        state.copyWith(
          status: SecurityMutationStatus.success,
          message: successMessage,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          message: 'Security settings could not be updated.',
        ),
      );
    }
  }
}
