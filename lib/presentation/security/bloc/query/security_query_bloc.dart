import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';

class SecurityQueryBloc extends Bloc<SecurityQueryEvent, SecurityQueryState> {
  SecurityQueryBloc(this._repository) : super(const SecurityQueryState()) {
    on<SecurityQueryLoad>(_onLoad);
    on<SecurityQueryRefresh>(_onRefresh);
    on<SecurityQueryLock>(_onLock);
    on<SecurityQueryResume>(_onResume);
    on<SecurityQueryUnlock>(_onUnlock);
  }
  final SecurityRepository _repository;
  void setPinAuthentication(Future<bool> Function()? callback) =>
      _repository.setPinAuthentication(callback);
  bool _foreground = true;
  int _session = 0;
  bool _nativeSuspended = false;
  bool _nativePausePending = false;
  bool _authenticationActive = false;

  void suspendForNativeInteraction() {
    _nativePausePending = true;
    add(const SecurityQueryEvent.lock());
  }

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
          vaultPasswordEnabled: settings.vaultPasswordEnabled,
          biometricUnlockEnabled: settings.biometricUnlockEnabled,
          appPinEnabled: settings.appPinEnabled,
          screenPrivacyEnabled: settings.screenPrivacyEnabled,
          hideCodes: settings.hideCodes,
          showNextCode: settings.showNextCode,
          tapToCopyEnabled: settings.tapToCopyEnabled,
          onlineIconsEnabled: settings.onlineIconsEnabled,
          showAccountName: settings.showAccountName,
          accountSort: settings.accountSort,
          gridViewEnabled: settings.gridViewEnabled,
          themeMode: settings.themeMode,
          accentColor: settings.accentColor,
          deviceAccent: settings.deviceAccent,
          onboardingComplete: settings.onboardingComplete,
          localeCode: settings.localeCode,
          isLocked:
              (settings.appLockEnabled || settings.vaultPasswordEnabled) &&
              (unlockAfterLoad ||
                  state.isLocked ||
                  (!_foreground && !_nativeSuspended)),
          secretsAccessible:
              _foreground &&
              (!(settings.appLockEnabled || settings.vaultPasswordEnabled) ||
                  (!unlockAfterLoad && state.secretsAccessible)),
          errorMessage: null,
        ),
      );
      if (_foreground &&
          (settings.appLockEnabled || settings.vaultPasswordEnabled) &&
          unlockAfterLoad) {
        add(const SecurityQueryEvent.unlock());
      }
    } catch (_) {
      _session++;
      _repository.clearVaultKey();
      emit(
        state.copyWith(
          status: SecurityQueryStatus.error,
          isLocked: true,
          secretsAccessible: false,
          errorMessage: 'Security settings could not be loaded.',
        ),
      );
    }
  }

  void _onLock(SecurityQueryLock event, Emitter<SecurityQueryState> emit) {
    _foreground = false;
    if (_nativePausePending) {
      _nativePausePending = false;
      _nativeSuspended = true;
      emit(state.copyWith(secretsAccessible: false));
      return;
    }
    _nativeSuspended = false;
    _repository.clearVaultKey();
    _session++;
    emit(
      state.copyWith(
        isLocked: state.appLockEnabled || state.vaultPasswordEnabled,
        secretsAccessible: false,
        status:
            (state.status == SecurityQueryStatus.authenticating ||
                state.status == SecurityQueryStatus.decrypting)
            ? SecurityQueryStatus.loaded
            : state.status,
        errorMessage: null,
      ),
    );
  }

  void _onResume(SecurityQueryResume event, Emitter<SecurityQueryState> emit) {
    _foreground = true;
    if (state.status == SecurityQueryStatus.initial ||
        state.status == SecurityQueryStatus.loading ||
        state.status == SecurityQueryStatus.error) {
      return;
    }
    if (_nativeSuspended) {
      _nativeSuspended = false;
      emit(state.copyWith(secretsAccessible: !state.isLocked));
      return;
    }
    if (state.isLocked &&
        (state.appLockEnabled || state.vaultPasswordEnabled)) {
      add(const SecurityQueryEvent.unlock());
      return;
    }
    if (state.appLockEnabled ||
        state.vaultPasswordEnabled ||
        state.secretsAccessible) {
      return;
    }
    emit(state.copyWith(secretsAccessible: true));
  }

  Future<void> _onUnlock(
    SecurityQueryUnlock event,
    Emitter<SecurityQueryState> emit,
  ) async {
    if (!_foreground ||
        !state.isLocked ||
        _authenticationActive ||
        state.status == SecurityQueryStatus.error) {
      return;
    }
    emit(
      state.copyWith(
        status: SecurityQueryStatus.authenticating,
        errorMessage: null,
      ),
    );
    final session = _session;
    _authenticationActive = true;
    bool authenticated;
    _repository.setVaultUnlockStarted(() {
      if (!emit.isDone && session == _session && _foreground) {
        emit(state.copyWith(status: SecurityQueryStatus.decrypting));
      }
    });
    try {
      authenticated = event.requestPassword == null
          ? await _repository.unlockAccounts()
          : await _repository.unlockWithPassword(event.requestPassword!);
    } catch (_) {
      authenticated = false;
    } finally {
      _repository.setVaultUnlockStarted(null);
      _authenticationActive = false;
    }
    if (session != _session || isClosed) {
      _repository.clearVaultKey();
      return;
    }
    if (!_foreground) {
      _repository.clearVaultKey();
      emit(state.copyWith(status: SecurityQueryStatus.loaded));
      return;
    }
    if (authenticated) {
      _authenticationActive = true;
      try {
        await _repository.finalizeAccountUnlock();
      } catch (_) {
        authenticated = false;
        _repository.clearVaultKey();
      } finally {
        _authenticationActive = false;
      }
      if (!_foreground || session != _session || isClosed) {
        _repository.clearVaultKey();
        return;
      }
    }
    emit(
      state.copyWith(
        status: SecurityQueryStatus.loaded,
        isLocked: !authenticated,
        secretsAccessible: authenticated,
        errorMessage: authenticated
            ? null
            : 'Authentication was not completed.',
      ),
    );
  }
}
