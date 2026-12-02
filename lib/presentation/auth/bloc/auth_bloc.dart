import 'dart:async';

import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Process-wide monotonic baseline used when the caller does not inject one.
final Stopwatch _processMonotonicWatch = Stopwatch()..start();
Duration _defaultMonotonic() => _processMonotonicWatch.elapsed;

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(
    this._repository, {
    this.graceDuration = const Duration(seconds: 30),
    this.nativeSuspendLimit = const Duration(minutes: 5),
    DateTime Function()? now,
    Duration Function()? monotonic,
    Timer Function(Duration, void Function())? timerFactory,
  }) : _now = now ?? DateTime.now,
       _monotonic = monotonic ?? _defaultMonotonic,
       _timerFactory = timerFactory ?? Timer.new,
       super(const AuthState()) {
    on<AuthLoad>(_onLoad);
    on<AuthRefresh>(_onRefresh);
    on<AuthLock>(_onLock);
    on<AuthResume>(_onResume);
    on<AuthUnlock>(_onUnlock);
    on<AuthCompleteOnboarding>(_onCompleteOnboarding);
    on<AuthResetVault>(_onResetVault);
  }
  final SecurityRepository _repository;

  /// Stable message shown when the SQLCipher key survived but its database did
  /// not, so the UI can offer a reset instead of a broken unlock.
  static const vaultMissingMessage =
      'Your saved accounts are unavailable on this install.';

  /// How long keys may stay in memory after a genuine background transition.
  final Duration graceDuration;

  /// Upper bound for a native picker / system prompt keeping keys in memory.
  final Duration nativeSuspendLimit;

  final DateTime Function() _now;
  final Duration Function() _monotonic;
  final Timer Function(Duration, void Function()) _timerFactory;

  void setPinAuthentication(Future<bool> Function()? callback) =>
      _repository.setPinAuthentication(callback);
  void setPasswordConfirmation(Future<bool> Function()? callback) =>
      _repository.setPasswordConfirmation(callback);
  void setPasswordRequester(Future<String?> Function()? callback) =>
      _passwordRequester = callback;
  bool _foreground = true;
  int _session = 0;
  int? _autoUnlockSession;
  bool _nativeSuspended = false;
  bool _nativePausePending = false;
  bool _authenticationActive = false;
  bool _covered = false;
  DateTime? _coveredSince;
  Duration? _coveredMonotonicSince;
  Timer? _coveredTimer;
  DateTime? _nativeSince;
  Duration? _nativeMonotonicSince;
  Timer? _nativeTimer;
  Future<String?> Function()? _passwordRequester;

  /// Starts at most one automatic unlock per lock session. A genuine background
  /// trip increments [_session] in [_performRealLock], so the next resume gets a
  /// fresh prompt, while a cancelled prompt in the same session is not repeated.
  void _autoUnlock() {
    if (_autoUnlockSession == _session) return;
    _autoUnlockSession = _session;
    add(const AuthEvent.unlock());
  }

  void suspendForNativeInteraction() {
    _nativePausePending = true;
    add(const AuthEvent.lock());
  }

  /// Expiry must not trust one clock: wall-clock time can jump, and Dart timers
  /// may not run while the app is suspended. A backwards wall jump is treated
  /// as expired so a clock change can never extend the window.
  bool _windowExpired(
    DateTime since,
    Duration monotonicSince,
    Duration limit,
  ) {
    final wall = _now().difference(since);
    if (wall.isNegative) return true;
    final monotonic = _monotonic() - monotonicSince;
    return (wall > monotonic ? wall : monotonic) >= limit;
  }

  void _beginCovered(Emitter<AuthState> emit) {
    _cancelNative();
    _covered = true;
    _coveredSince = _now();
    _coveredMonotonicSince = _monotonic();
    _startCoveredTimer();
    emit(
      state.copyWith(
        covered: true,
        nativeSuspended: false,
        errorMessage: null,
      ),
    );
  }

  void _beginNativeSuspension(Emitter<AuthState> emit) {
    _cancelCovered();
    _nativeSuspended = true;
    _nativeSince = _now();
    _nativeMonotonicSince = _monotonic();
    _startNativeTimer();
    emit(state.copyWith(nativeSuspended: true, covered: false));
  }

  void _startCoveredTimer() {
    _coveredTimer?.cancel();
    _coveredTimer = null;
    if (graceDuration <= Duration.zero) return;
    _coveredTimer = _timerFactory(graceDuration, () {
      if (isClosed || !_covered || _foreground) return;
      add(const AuthEvent.lock(immediate: true));
    });
  }

  void _startNativeTimer() {
    _nativeTimer?.cancel();
    _nativeTimer = null;
    _nativeTimer = _timerFactory(nativeSuspendLimit, () {
      if (isClosed || !_nativeSuspended || _foreground) return;
      add(const AuthEvent.lock(immediate: true));
    });
  }

  void _cancelCovered() {
    _coveredTimer?.cancel();
    _coveredTimer = null;
    _covered = false;
    _coveredSince = null;
    _coveredMonotonicSince = null;
  }

  void _cancelNative() {
    _nativeTimer?.cancel();
    _nativeTimer = null;
    _nativeSuspended = false;
    _nativeSince = null;
    _nativeMonotonicSince = null;
  }

  void _performRealLock(Emitter<AuthState> emit) {
    _cancelCovered();
    _cancelNative();
    _repository.clearVaultKey();
    _session++;
    emit(
      state.copyWith(
        covered: false,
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

  Future<void> _onLoad(AuthLoad event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));
    await _load(emit, unlockAfterLoad: true);
  }

  Future<void> _onRefresh(AuthRefresh event, Emitter<AuthState> emit) =>
      _load(emit);

  Future<void> _load(
    Emitter<AuthState> emit, {
    bool unlockAfterLoad = false,
  }) async {
    try {
      final settings = await _repository.loadSettings();
      final orphaned = settings.vaultOrphaned;
      emit(
        state.copyWith(
          status: _authenticationActive ? state.status : AuthStatus.loaded,
          appLockEnabled: settings.appLockEnabled,
          vaultPasswordEnabled: settings.vaultPasswordEnabled,
          biometricUnlockEnabled: settings.biometricUnlockEnabled,
          appPinEnabled: settings.appPinEnabled,
          onboardingComplete: settings.onboardingComplete,
          vaultMissing: orphaned,
          isLocked:
              orphaned ||
              ((settings.appLockEnabled || settings.vaultPasswordEnabled) &&
                  (unlockAfterLoad ||
                      state.isLocked ||
                      (!_foreground && !_nativeSuspended && !_covered))),
          secretsAccessible:
              !orphaned &&
              (_foreground || _nativeSuspended || _covered) &&
              (!(settings.appLockEnabled || settings.vaultPasswordEnabled) ||
                  (!unlockAfterLoad && state.secretsAccessible)),
          errorMessage: orphaned ? vaultMissingMessage : null,
        ),
      );
      if (!orphaned &&
          _foreground &&
          (settings.appLockEnabled || settings.vaultPasswordEnabled) &&
          unlockAfterLoad) {
        _autoUnlock();
      }
    } catch (_) {
      _cancelCovered();
      _cancelNative();
      _session++;
      _repository.clearVaultKey();
      emit(
        state.copyWith(
          status: AuthStatus.error,
          covered: false,
          nativeSuspended: false,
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
      _beginNativeSuspension(emit);
      return;
    }
    final hasLock = state.appLockEnabled || state.vaultPasswordEnabled;
    if (event.immediate ||
        !hasLock ||
        state.isLocked ||
        state.status != AuthStatus.loaded ||
        graceDuration <= Duration.zero) {
      _performRealLock(emit);
      return;
    }
    // A repeated background signal must never restart the grace window.
    if (_covered) return;
    _beginCovered(emit);
  }

  void _onResume(AuthResume event, Emitter<AuthState> emit) {
    _foreground = true;
    if (_nativeSuspended) {
      final expired = _windowExpired(
        _nativeSince!,
        _nativeMonotonicSince!,
        nativeSuspendLimit,
      );
      if (expired) {
        _performRealLock(emit);
        if (!_authenticationActive &&
            (state.appLockEnabled || state.vaultPasswordEnabled)) {
          _autoUnlock();
        }
        return;
      }
      _cancelNative();
      emit(state.copyWith(nativeSuspended: false));
      return;
    }
    if (_covered) {
      final expired = _windowExpired(
        _coveredSince!,
        _coveredMonotonicSince!,
        graceDuration,
      );
      if (expired) {
        _performRealLock(emit);
        if (!_authenticationActive &&
            (state.appLockEnabled || state.vaultPasswordEnabled)) {
          _autoUnlock();
        }
        return;
      }
      _cancelCovered();
      emit(state.copyWith(covered: false));
      return;
    }
    if (state.status == AuthStatus.initial ||
        state.status == AuthStatus.loading ||
        state.status == AuthStatus.error) {
      return;
    }
    if (!_authenticationActive &&
        state.isLocked &&
        (state.appLockEnabled || state.vaultPasswordEnabled)) {
      _autoUnlock();
      return;
    }
    if (state.appLockEnabled ||
        state.vaultPasswordEnabled ||
        state.secretsAccessible) {
      return;
    }
    emit(state.copyWith(secretsAccessible: true));
  }

  Future<void> _onUnlock(AuthUnlock event, Emitter<AuthState> emit) async {
    if (!_foreground ||
        !state.isLocked ||
        state.vaultMissing ||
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
    final requester = event.requestPassword ?? _passwordRequester;
    final usePassword = requester != null && state.vaultPasswordEnabled;
    var passwordPrompted = false;
    String? passwordResult;
    Future<String?> requestPassword() async {
      passwordPrompted = true;
      passwordResult = await requester!();
      return passwordResult;
    }

    bool authenticated;
    _repository.setVaultUnlockStarted(() {
      if (!emit.isDone &&
          session == _session &&
          (_foreground || _nativeSuspended)) {
        emit(state.copyWith(status: AuthStatus.decrypting));
      }
    });
    try {
      authenticated = !usePassword
          ? (event.usePin
                ? await _repository.unlockAccounts(usePin: true)
                : await _repository.unlockAccounts())
          : event.useVaultPassword
          ? await _repository.recoverWithPassword(requestPassword)
          : (event.usePin
                ? await _repository.unlockWithPassword(
                    requestPassword,
                    usePin: true,
                  )
                : await _repository.unlockWithPassword(requestPassword));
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
            : passwordPrompted
            ? (passwordResult == null ? null : 'Incorrect vault password.')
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
      // Never finish onboarding around a vault that is not actually open.
      if (!await _repository.isVaultReady()) {
        if (session == _session && !emit.isDone) {
          emit(
            state.copyWith(
              status: AuthStatus.loaded,
              errorMessage: 'Security settings could not be updated.',
            ),
          );
        }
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

  Future<void> _onResetVault(
    AuthResetVault event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.vaultMissing || _authenticationActive) return;
    _authenticationActive = true;
    emit(
      state.copyWith(status: AuthStatus.authenticating, errorMessage: null),
    );
    try {
      await _repository.resetOrphanedVault();
    } catch (_) {
      _authenticationActive = false;
      if (!emit.isDone) {
        emit(
          state.copyWith(
            status: AuthStatus.loaded,
            isLocked: true,
            secretsAccessible: false,
            errorMessage: 'Security settings could not be updated.',
          ),
        );
      }
      return;
    }
    _authenticationActive = false;
    if (isClosed) return;
    // Reload so onboarding appears and the orphaned lock screen disappears.
    await _load(emit);
  }
}
