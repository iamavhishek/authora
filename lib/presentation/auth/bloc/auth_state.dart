import 'package:freezed_annotation/freezed_annotation.dart';
part 'auth_state.freezed.dart';

enum AuthStatus {
  initial,
  loading,
  loaded,
  authenticating,
  decrypting,
  settingPassword,
  error,
}

@freezed
abstract class AuthState with _$AuthState {
  const factory AuthState({
    @Default(AuthStatus.initial) AuthStatus status,
    @Default(false) bool appLockEnabled,
    @Default(false) bool vaultPasswordEnabled,
    @Default(false) bool biometricUnlockEnabled,
    @Default(false) bool appPinEnabled,
    @Default(false) bool onboardingComplete,
    @Default(false) bool isLocked,
    @Default(false) bool secretsAccessible,
    @Default(false) bool nativeSuspended,
    @Default(false) bool covered,
    @Default(false) bool vaultMissing,
    String? errorMessage,
  }) = _AuthState;
}
