import 'package:freezed_annotation/freezed_annotation.dart';
part 'auth_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class AuthEvent with _$AuthEvent {
  const factory AuthEvent.load() = AuthLoad;
  const factory AuthEvent.refresh() = AuthRefresh;
  const factory AuthEvent.lock({@Default(false) bool immediate}) = AuthLock;
  const factory AuthEvent.resume() = AuthResume;
  const factory AuthEvent.unlock({
    Future<String?> Function()? requestPassword,
    @Default(false) bool usePin,
    @Default(false) bool useVaultPassword,
  }) = AuthUnlock;
  const factory AuthEvent.completeOnboarding({
    required Future<String?> Function() requestPassword,
  }) = AuthCompleteOnboarding;
  const factory AuthEvent.resetVault() = AuthResetVault;
}
