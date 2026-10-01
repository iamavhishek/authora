import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';

class SecurityQueryBloc extends Bloc<SecurityQueryEvent, SecurityQueryState> {
  SecurityQueryBloc(this._repository) : super(const SecurityQueryState()) {
    on<SecurityQueryLoad>(_onLoad);
    on<SecurityQueryRefresh>(_onRefresh);
    on<SecurityQueryLock>(_onLock);
    on<SecurityQueryUnlock>(_onUnlock);
  }
  final SecurityRepository _repository;

  Future<void> _onLoad(
    SecurityQueryLoad event,
    Emitter<SecurityQueryState> emit,
  ) async {
    emit(state.copyWith(status: SecurityQueryStatus.loading));
    await _load(emit, unlockAfterLoad: true);
  }

  Future<void> _onRefresh(
    SecurityQueryRefresh event,
    Emitter<SecurityQueryState> emit,
  ) => _load(emit);

  Future<void> _load(
    Emitter<SecurityQueryState> emit, {
    bool unlockAfterLoad = false,
  }) async {
    try {
      final settings = await _repository.loadSettings();
      await _repository.setScreenPrivacyEnabled(settings.screenPrivacyEnabled);
      emit(
        state.copyWith(
          status: SecurityQueryStatus.loaded,
          appLockEnabled: settings.appLockEnabled,
          screenPrivacyEnabled: settings.screenPrivacyEnabled,
          hideCodes: settings.hideCodes,
          showNextCode: settings.showNextCode,
          themeMode: settings.themeMode,
          accentColor: settings.accentColor,
          deviceAccent: settings.deviceAccent,
          onboardingComplete: settings.onboardingComplete,
          isLocked: settings.appLockEnabled && unlockAfterLoad,
          errorMessage: null,
        ),
      );
      if (settings.appLockEnabled && unlockAfterLoad) {
        add(const SecurityQueryEvent.unlock());
      }
    } catch (_) {
      emit(
        state.copyWith(
          status: SecurityQueryStatus.error,
          errorMessage: 'Security settings could not be loaded.',
        ),
      );
    }
  }

  void _onLock(SecurityQueryLock event, Emitter<SecurityQueryState> emit) {
    if (!state.appLockEnabled ||
        state.status == SecurityQueryStatus.authenticating) {
      return;
    }
    emit(state.copyWith(isLocked: true, errorMessage: null));
  }

  Future<void> _onUnlock(
    SecurityQueryUnlock event,
    Emitter<SecurityQueryState> emit,
  ) async {
    if (!state.isLocked || state.status == SecurityQueryStatus.authenticating) {
      return;
    }
    emit(
      state.copyWith(
        status: SecurityQueryStatus.authenticating,
        errorMessage: null,
      ),
    );
    final authenticated = await _repository.authenticate();
    emit(
      state.copyWith(
        status: SecurityQueryStatus.loaded,
        isLocked: !authenticated,
        errorMessage: authenticated
            ? null
            : 'Authentication was not completed.',
      ),
    );
  }
}
