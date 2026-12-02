import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_query_state.freezed.dart';

enum SecurityQueryStatus {
  initial,
  loading,
  loaded,
  error,
}

@freezed
abstract class SecurityQueryState with _$SecurityQueryState {
  const factory SecurityQueryState({
    @Default(SecurityQueryStatus.initial) SecurityQueryStatus status,
    @Default(false) bool appLockEnabled,
    @Default(false) bool vaultPasswordEnabled,
    @Default(false) bool biometricUnlockEnabled,
    @Default(false) bool appPinEnabled,
    @Default(true) bool screenPrivacyEnabled,
    // Privacy-critical defaults: until the critical settings load, behave as
    // if codes are hidden and account names are not shown.
    @Default(true) bool hideCodes,
    @Default(false) bool copyWhenHiddenEnabled,
    @Default(false) bool showNextCode,
    @Default(false) bool tapToCopyEnabled,
    @Default(false) bool onlineIconsEnabled,
    @Default(false) bool showAccountName,
    @Default('oldest') String accountSort,
    @Default(false) bool gridViewEnabled,
    @Default('system') String themeMode,
    @Default('emerald') String accentColor,
    @Default('system') String localeCode,
    int? deviceAccent,
    @Default(false) bool onboardingComplete,
    @Default(false) bool vaultOrphaned,
    String? errorMessage,
  }) = _SecurityQueryState;
}
