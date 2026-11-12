import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthLoad>(_onLoad);
    on<AuthRefresh>(_onRefresh);
    on<AuthLock>(_onLock);
    on<AuthResume>(_onResume);
    on<AuthUnlock>(_onUnlock);
    on<AuthCompleteOnboarding>(_onCompleteOnboarding);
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
    add(const AuthEvent.lock());
  }

  Future<void> _onLoad(
    AuthLoad event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    await _load(emit, unlockAfterLoad: true);
  }

  Future<void> _onRefresh(
    AuthRefresh event,
    Emitter<AuthState> emit,
  ) => _load(emit);

  Future<void> _load(
    Emitter<AuthState> emit, {
    bool unlockAfterLoad = false,
  }) async {
    try {
      final settings = await _repository.loadSettings();
      emit(
        state.copyWith(
          status: _authenticationActive ? state.status : AuthStatus.loaded,
          appLockEnabled: settings.appLockEnabled,
          vaultPasswordEnabled: settings.vaultPasswordEnabled,
          biometricUnlockEnabled: settings.biometricUnlockEnabled,
          appPinEnabled: settings.appPinEnabled,
          onboardingComplete: settings.onboardingComplete,
          isLocked:
              (settings.appLockEnabled || settings.vaultPasswordEnabled) &&
              (unlockAfterLoad ||
                  state.isLocked ||
                  (!_foreground && !_nativeSuspended)),
          secretsAccessible:
              (_foreground || _nativeSuspended) &&
              (!(settings.appLockEnabled || settings.vaultPasswordEnabled) ||
                  (!unlockAfterLoad && state.secretsAccessible)),
          errorMessage: null,
        ),
      );
      if (_foreground &&
          (settings.appLockEnabled || settings.vaultPasswordEnabled) &&
          unlockAfterLoad) {
        add(const AuthEvent.unlock());
      }
    } catch (_) {
      _session++;
      _repository.clearVaultKey();
      emit(
        state.copyWith(
          status: AuthStatus.error,
          isLocked: true,
          secretsAccessible: false,
          errorMessage: 'Security settings could not be loaded.',
        ),
      );
    }
  }

  void _onLock(AuthLock event, Emitter<AuthState> emit) {
    _foreground = false;
    if (_nativePausePending) {
      _nativePausePending = false;
      _nativeSuspended = true;
      emit(state.copyWith(nativeSuspended: true));
      return;
    }
    _nativeSuspended = false;
    _repository.clearVaultKey();
    _session++;
    emit(
      state.copyWith(
        nativeSuspended: false,
        isLocked: state.appLockEnabled || state.vaultPasswordEnabled,
        secretsAccessible: false,
        status:
            (state.status == AuthStatus.authenticating ||
                state.status == AuthStatus.decrypting ||
                state.status == AuthStatus.settingPassword)
            ? AuthStatus.loaded
            : state.status,
        errorMessage: null,
      ),
    );
  }

  void _onResume(AuthResume event, Emitter<AuthState> emit) {
    _foreground = true;
    if (state.status == AuthStatus.initial ||
        state.status == AuthStatus.loading ||
        state.status == AuthStatus.error) {
      return;
    }
    if (_nativeSuspended) {
      _nativeSuspended = false;
      emit(state.copyWith(nativeSuspended: false));
      return;
    }
    if (!_authenticationActive &&
        state.isLocked &&
        (state.appLockEnabled || state.vaultPasswordEnabled)) {
      add(const AuthEvent.unlock());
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
    AuthUnlock event,
    Emitter<AuthState> emit,
  ) async {
    if (!_foreground ||
        !state.isLocked ||
        _authenticationActive ||
        state.status == AuthStatus.error) {
      return;
    }
    emit(
      state.copyWith(
        status: AuthStatus.authenticating,
        errorMessage: null,
      ),
    );
    final session = _session;
    _authenticationActive = true;
    bool authenticated;
    _repository.setVaultUnlockStarted(() {
      if (!emit.isDone &&
          session == _session &&
          (_foreground || _nativeSuspended)) {
        emit(state.copyWith(status: AuthStatus.decrypting));
      }
    });
    try {
      authenticated = event.requestPassword == null
          ? (event.usePin
                ? await _repository.unlockAccounts(usePin: true)
                : await _repository.unlockAccounts())
          : (event.usePin
                ? await _repository.unlockWithPassword(
                    event.requestPassword!,
                    usePin: true,
                  )
                : await _repository.unlockWithPassword(event.requestPassword!));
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
    if (!_foreground && !_nativeSuspended) {
      _repository.clearVaultKey();
      emit(state.copyWith(status: AuthStatus.loaded));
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
      if ((!_foreground && !_nativeSuspended) ||
          session != _session ||
          isClosed) {
        _repository.clearVaultKey();
        return;
      }
    }
    emit(
      state.copyWith(
        status: AuthStatus.loaded,
        isLocked: !authenticated,
        secretsAccessible: authenticated,
        errorMessage: authenticated
            ? null
            : state.vaultPasswordEnabled && !state.appLockEnabled
            ? null
            : 'Authentication was not completed.',
      ),
    );
  }

  Future<void> _onCompleteOnboarding(
    AuthCompleteOnboarding event,
    Emitter<AuthState> emit,
  ) async {
    if (!_foreground || state.isLocked || _authenticationActive) return;
    final session = _session;
    _authenticationActive = true;
    emit(
      state.copyWith(status: AuthStatus.settingPassword, errorMessage: null),
    );
    try {
      final completed = await _repository.setupVaultPassword(
        event.requestPassword,
      );
      if (!completed) {
        if (session == _session && !emit.isDone) {
          emit(state.copyWith(status: AuthStatus.loaded));
        }
        return;
      }
      if (session != _session || (!_foreground && !_nativeSuspended)) {
        _repository.clearVaultKey();
        emit(
          state.copyWith(
            status: AuthStatus.loaded,
            vaultPasswordEnabled: true,
            isLocked: true,
            secretsAccessible: false,
          ),
        );
        return;
      }
      await _repository.setOnboardingComplete();
      if (session != _session || (!_foreground && !_nativeSuspended)) return;
      emit(
        state.copyWith(
          status: AuthStatus.loaded,
          vaultPasswordEnabled: true,
          onboardingComplete: true,
          isLocked: false,
          secretsAccessible: true,
        ),
      );
    } catch (_) {
      if (session == _session && !emit.isDone) {
        emit(
          state.copyWith(
            status: AuthStatus.loaded,
            errorMessage: 'Security settings could not be updated.',
          ),
        );
      }
    } finally {
      _authenticationActive = false;
    }
  }
}
