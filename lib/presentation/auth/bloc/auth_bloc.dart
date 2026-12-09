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
    on<AuthResetVault>(_onResetVault);
  }
  final SecurityRepository _repository;

  /// How long keys may stay in memory after a genuine background transition.
  final Duration graceDuration;

  /// Upper bound for a native picker / system prompt keeping keys in memory.
  final Duration nativeSuspendLimit;

  final DateTime Function() _now;
  final Duration Function() _monotonic;
  final Timer Function(Duration, void Function()) _timerFactory;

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
        error: null,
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
        activity: AuthActivity.idle,
        covered: false,
        nativeSuspended: false,
        isLocked: state.appLockEnabled || state.vaultPasswordEnabled,
        secretsAccessible: false,
        error: null,
      ),
    );
  }

  Future<void> _onLoad(AuthLoad event, Emitter<AuthState> emit) async {
    emit(state.copyWith(lifecycle: AuthLifecycle.loading));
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
      final orphaned = settings.vaultMissing;
      emit(
        state.copyWith(
          lifecycle: AuthLifecycle.ready,
          appLockEnabled: settings.appLockEnabled,
          vaultPasswordEnabled: settings.vaultPasswordEnabled,
          biometricUnlockEnabled: settings.biometricUnlockEnabled,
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
          error: orphaned ? AuthError.vaultMissing : null,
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
          lifecycle: AuthLifecycle.failed,
          activity: AuthActivity.idle,
          covered: false,
          nativeSuspended: false,
          isLocked: true,
          secretsAccessible: false,
          error: AuthError.settingsLoadFailed,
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
        state.lifecycle != AuthLifecycle.ready ||
        state.activity != AuthActivity.idle ||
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
    if (state.lifecycle == AuthLifecycle.initial ||
        state.lifecycle == AuthLifecycle.loading ||
        state.lifecycle == AuthLifecycle.failed) {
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
        state.lifecycle == AuthLifecycle.failed) {
      return;
    }
    emit(
      state.copyWith(
        activity: AuthActivity.authenticating,
        error: null,
      ),
    );
    final session = _session;
    _authenticationActive = true;
    final requester =
        event.requestPassword ??
        (_repository.hasPasswordRequester
            ? _repository.requestVaultPassword
            : null);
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
        emit(state.copyWith(activity: AuthActivity.decrypting));
      }
    });
    try {
      authenticated = !usePassword
          ? await _repository.unlockAccounts()
          : event.useVaultPassword
          ? await _repository.recoverWithPassword(requestPassword)
          : await _repository.unlockWithPassword(requestPassword);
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
      emit(state.copyWith(activity: AuthActivity.idle));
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
        lifecycle: AuthLifecycle.ready,
        activity: AuthActivity.idle,
        isLocked: !authenticated,
        secretsAccessible: authenticated,
        error: authenticated
            ? null
            : passwordPrompted
            ? (passwordResult == null ? null : AuthError.incorrectPassword)
            : state.vaultPasswordEnabled && !state.appLockEnabled
            ? null
            : AuthError.authenticationNotCompleted,
      ),
    );
  }

  Future<void> _onResetVault(
    AuthResetVault event,
    Emitter<AuthState> emit,
  ) async {
    if (!state.vaultMissing || _authenticationActive) return;
    _authenticationActive = true;
    emit(
      state.copyWith(
        activity: AuthActivity.authenticating,
        error: null,
      ),
    );
    try {
      await _repository.resetOrphanedVault();
    } catch (_) {
      _authenticationActive = false;
      if (!emit.isDone) {
        emit(
          state.copyWith(
            activity: AuthActivity.idle,
            isLocked: true,
            secretsAccessible: false,
            error: AuthError.updateFailed,
          ),
        );
      }
      return;
    }
    _authenticationActive = false;
    if (isClosed) return;
    emit(state.copyWith(activity: AuthActivity.idle));
    // Reload so onboarding appears and the orphaned lock screen disappears.
    await _load(emit);
  }
}
