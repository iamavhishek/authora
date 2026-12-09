import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

/// Where the settings/vault bootstrap is in its lifecycle.
enum AuthLifecycle { initial, loading, ready, failed }

/// What the user is currently doing. Lifecycle stays [AuthLifecycle.ready]
/// while an activity is in flight.
enum AuthActivity { idle, authenticating, decrypting }

/// Which top-level surface the app should show.
enum AuthPage { splash, lock, onboarding, app }

/// Stable, localizable failures. UI maps these to copy; the Bloc never emits
/// English strings.
enum AuthError {
  settingsLoadFailed,
  vaultMissing,
  incorrectPassword,
  authenticationNotCompleted,
  updateFailed,
}

@freezed
abstract class AuthState with _$AuthState {
  const AuthState._();
  const factory AuthState({
    @Default(AuthLifecycle.initial) AuthLifecycle lifecycle,
    @Default(AuthActivity.idle) AuthActivity activity,
    @Default(false) bool appLockEnabled,
    @Default(false) bool vaultPasswordEnabled,
    @Default(false) bool biometricUnlockEnabled,
    @Default(false) bool onboardingComplete,
    @Default(false) bool isLocked,
    @Default(false) bool secretsAccessible,
    @Default(false) bool nativeSuspended,
    @Default(false) bool covered,
    @Default(false) bool vaultMissing,
    AuthError? error,
  }) = _AuthState;

  /// Which top-level surface owns the screen. Raw flags like [covered] and
  /// [nativeSuspended] stay on the state so gates can still cover content.
  AuthPage get page {
    if (lifecycle == AuthLifecycle.initial ||
        lifecycle == AuthLifecycle.loading) {
      return AuthPage.splash;
    }
    if (lifecycle == AuthLifecycle.failed || vaultMissing || isLocked) {
      return AuthPage.lock;
    }
    return onboardingComplete ? AuthPage.app : AuthPage.onboarding;
  }
}
