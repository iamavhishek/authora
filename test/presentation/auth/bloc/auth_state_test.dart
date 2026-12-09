import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AuthPage projects lifecycle, lock, and onboarding flags', () {
    expect(const AuthState().page, AuthPage.splash);
    expect(
      const AuthState(lifecycle: AuthLifecycle.loading).page,
      AuthPage.splash,
    );
    expect(
      const AuthState(lifecycle: AuthLifecycle.failed).page,
      AuthPage.lock,
    );
    expect(
      const AuthState(
        lifecycle: AuthLifecycle.ready,
        vaultMissing: true,
      ).page,
      AuthPage.lock,
    );
    expect(
      const AuthState(lifecycle: AuthLifecycle.ready, isLocked: true).page,
      AuthPage.lock,
    );
    expect(
      const AuthState(lifecycle: AuthLifecycle.ready).page,
      AuthPage.onboarding,
    );
    expect(
      const AuthState(
        lifecycle: AuthLifecycle.ready,
        onboardingComplete: true,
      ).page,
      AuthPage.app,
    );
  });

  test('covered and native suspension keep the current content page', () {
    expect(
      const AuthState(
        lifecycle: AuthLifecycle.ready,
        onboardingComplete: true,
        secretsAccessible: true,
        nativeSuspended: true,
      ).page,
      AuthPage.app,
    );
    expect(
      const AuthState(
        lifecycle: AuthLifecycle.ready,
        secretsAccessible: true,
        covered: true,
      ).page,
      AuthPage.onboarding,
    );
  });

  test('decrypting is an activity, not a page', () {
    expect(
      const AuthState(
        lifecycle: AuthLifecycle.ready,
        activity: AuthActivity.decrypting,
        onboardingComplete: true,
      ).page,
      AuthPage.app,
    );
  });

  test('a locked vault wins over an in-flight activity', () {
    expect(
      const AuthState(
        lifecycle: AuthLifecycle.ready,
        activity: AuthActivity.authenticating,
        isLocked: true,
      ).page,
      AuthPage.lock,
    );
  });
}
