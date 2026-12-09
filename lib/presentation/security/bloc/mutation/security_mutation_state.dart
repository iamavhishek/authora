import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_mutation_state.freezed.dart';

enum SecurityMutationStatus { idle, inProgress, success, failure }

/// Identifies which setting an operation mutates so UI can scope progress and
/// the root listener can decide what needs refreshing.
enum SecurityMutationOperation {
  vaultSetup,
  appLock,
  biometrics,
  screenPrivacy,
  codesHidden,
  nextCode,
  onlineIcons,
  copyWhenHidden,
  tapToCopy,
  accountName,
  accountSort,
  gridView,
  theme,
  accent,
  locale,
}

@freezed
abstract class SecurityMutationState with _$SecurityMutationState {
  const factory SecurityMutationState({
    @Default(SecurityMutationStatus.idle) SecurityMutationStatus status,
    SecurityMutationOperation? operation,
    String? message,
  }) = _SecurityMutationState;
}
