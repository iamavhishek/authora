import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';

class SecurityMutationBloc
    extends Bloc<SecurityMutationEvent, SecurityMutationState> {
  SecurityMutationBloc(this._repository)
    : super(const SecurityMutationState()) {
    on<SecurityMutationCopySensitiveCode>(_onCopySensitiveCode);
    on<SecurityMutationSetAppLock>(_onSetAppLock);
    on<SecurityMutationSetScreenPrivacy>(_onSetScreenPrivacy);
    on<SecurityMutationSetCodesHidden>(_onSetCodesHidden);
    on<SecurityMutationSetNextCodeShown>(_onSetNextCodeShown);
    on<SecurityMutationSetOnlineIcons>((event, emit) async {
      emit(state.copyWith(status: SecurityMutationStatus.inProgress));
      await _save(
        emit,
        () => _repository.setOnlineIconsEnabled(event.enabled),
        null,
      );
    });
    on<SecurityMutationSetCopyWhenHidden>((event, emit) async {
      emit(state.copyWith(status: SecurityMutationStatus.inProgress));
      if (event.enabled) {
        try {
          if (!await _repository.canAuthenticate()) {
            emit(
              state.copyWith(
                status: SecurityMutationStatus.failure,
                message: 'Set an app PIN or enroll biometrics first.',
              ),
            );
            return;
          }
          if (!await _repository.authenticate()) {
            emit(
              state.copyWith(
                status: SecurityMutationStatus.failure,
                message: 'Authenticate to enable copying hidden codes.',
              ),
            );
            return;
          }
        } catch (_) {
          emit(
            state.copyWith(
              status: SecurityMutationStatus.failure,
              message: 'Authenticate to enable copying hidden codes.',
            ),
          );
          return;
        }
      }
      await _save(
        emit,
        () => _repository.setCopyWhenHiddenEnabled(event.enabled),
        null,
      );
    });
    on<SecurityMutationSetTapToCopy>((event, emit) async {
      emit(state.copyWith(status: SecurityMutationStatus.inProgress));
      if (event.enabled) {
        try {
          if (!await _repository.canAuthenticate()) {
            emit(
              state.copyWith(
                status: SecurityMutationStatus.failure,
                message: 'Set an app PIN or enroll biometrics first.',
              ),
            );
            return;
          }
          if (!await _repository.authenticate()) {
            emit(
              state.copyWith(
                status: SecurityMutationStatus.failure,
                message: 'Authenticate to enable tap to copy.',
              ),
            );
            return;
          }
        } catch (_) {
          emit(
            state.copyWith(
              status: SecurityMutationStatus.failure,
              message: 'Authenticate to enable tap to copy.',
            ),
          );
          return;
        }
      }
      await _save(
        emit,
        () => _repository.setTapToCopyEnabled(event.enabled),
        null,
      );
    });
    on<SecurityMutationSetThemeMode>(_onSetThemeMode);
    on<SecurityMutationSetAccountNameShown>((event, emit) async {
      emit(state.copyWith(status: SecurityMutationStatus.inProgress));
      if (event.shown) {
        try {
          if (!await _repository.canAuthenticate()) {
            emit(
              state.copyWith(
                status: SecurityMutationStatus.failure,
                message: 'Set an app PIN or enroll biometrics first.',
              ),
            );
            return;
          }
          if (!await _repository.authenticate()) {
            emit(
              state.copyWith(
                status: SecurityMutationStatus.failure,
                message: 'Authenticate to show account names.',
              ),
            );
            return;
          }
        } catch (_) {
          emit(
            state.copyWith(
              status: SecurityMutationStatus.failure,
              message: 'Authenticate to show account names.',
            ),
          );
          return;
        }
      }
      await _save(
        emit,
        () => _repository.setAccountNameShown(event.shown),
        null,
      );
    });
    on<SecurityMutationSetAccountSort>((event, emit) async {
      emit(state.copyWith(status: SecurityMutationStatus.inProgress));
      await _save(emit, () => _repository.setAccountSort(event.sort), null);
    });
    on<SecurityMutationSetGridView>((event, emit) async {
      emit(state.copyWith(status: SecurityMutationStatus.inProgress));
      await _save(
        emit,
        () => _repository.setGridViewEnabled(event.enabled),
        null,
      );
    });
    on<SecurityMutationSetAccentColor>(_onSetAccentColor);
    on<SecurityMutationSetLocaleCode>(_onSetLocaleCode);
    on<SecurityMutationReset>(
      (event, emit) => emit(const SecurityMutationState()),
    );
  }
  final SecurityRepository _repository;

  Future<void> _onCopySensitiveCode(
    SecurityMutationCopySensitiveCode event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    await _save(
      emit,
      () => _repository.copySensitiveCode(event.code),
      'Code copied',
    );
  }

  Future<void> _onSetAppLock(
    SecurityMutationSetAppLock event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    final available = await _repository.canAuthenticate();
    if (!available) {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          message: 'Set an app PIN or enroll biometrics first.',
        ),
      );
      return;
    }
    if (!await _repository.authenticateAppLockChange(event.enabled)) {
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          message: event.enabled
              ? 'Authenticate to enable app lock.'
              : 'Authenticate to disable app lock.',
        ),
      );
      return;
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
    if (!event.enabled) {
      final available = await _repository.canAuthenticate();
      if (!available) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Set an app PIN or enroll biometrics first.',
          ),
        );
        return;
      }
      if (!await _repository.authenticate()) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Authenticate to disable screen privacy.',
          ),
        );
        return;
      }
    }
    await _save(
      emit,
      () => _repository.setScreenPrivacyEnabled(event.enabled),
      event.enabled ? 'Screen privacy enabled' : 'Screen privacy disabled',
    );
  }

  Future<void> _onSetCodesHidden(
    SecurityMutationSetCodesHidden event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    if (!event.hidden) {
      final available = await _repository.canAuthenticate();
      if (!available) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Set an app PIN or enroll biometrics first.',
          ),
        );
        return;
      }
      if (!await _repository.authenticate()) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Authenticate to show verification codes.',
          ),
        );
        return;
      }
    }
    await _save(
      emit,
      () => _repository.setCodesHidden(event.hidden),
      event.hidden ? 'Verification codes hidden' : 'Verification codes visible',
    );
  }

  Future<void> _onSetNextCodeShown(
    SecurityMutationSetNextCodeShown event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    if (event.shown) {
      final available = await _repository.canAuthenticate();
      if (!available) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Set an app PIN or enroll biometrics first.',
          ),
        );
        return;
      }
      if (!await _repository.authenticate()) {
        emit(
          state.copyWith(
            status: SecurityMutationStatus.failure,
            message: 'Authenticate to show the next code.',
          ),
        );
        return;
      }
    }
    await _save(
      emit,
      () => _repository.setNextCodeShown(event.shown),
      event.shown ? 'Next code preview enabled' : 'Next code preview disabled',
    );
  }

  Future<void> _onSetThemeMode(
    SecurityMutationSetThemeMode event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    await _save(
      emit,
      () => _repository.setThemeMode(event.mode),
      null,
    );
  }

  Future<void> _onSetAccentColor(
    SecurityMutationSetAccentColor event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    await _save(
      emit,
      () => _repository.setAccentColor(event.color),
      null,
    );
  }

  Future<void> _onSetLocaleCode(
    SecurityMutationSetLocaleCode event,
    Emitter<SecurityMutationState> emit,
  ) async {
    emit(state.copyWith(status: SecurityMutationStatus.inProgress));
    await _save(
      emit,
      () => _repository.setLocaleCode(event.code),
      null,
    );
  }

  Future<void> _save(
    Emitter<SecurityMutationState> emit,
    Future<void> Function() action,
    String? successMessage,
  ) async {
    try {
      await action();
      emit(
        state.copyWith(
          status: SecurityMutationStatus.success,
          message: successMessage,
        ),
      );
    } catch (error) {
      // Surfaced in console runs; the UI keeps the generic message so
      // platform error details never leak into snackbars.
      debugPrint('Security settings could not be updated: $error');
      emit(
        state.copyWith(
          status: SecurityMutationStatus.failure,
          message: 'Security settings could not be updated.',
        ),
      );
    }
  }
}
