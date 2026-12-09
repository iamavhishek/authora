import 'package:freezed_annotation/freezed_annotation.dart';

part 'security_mutation_event.freezed.dart';

@Freezed(toStringOverride: false)
sealed class SecurityMutationEvent with _$SecurityMutationEvent {
  const factory SecurityMutationEvent.createVaultPassword({
    required Future<String?> Function() requestPassword,
  }) = SecurityMutationCreateVaultPassword;
  const factory SecurityMutationEvent.setAppLock(bool enabled) =
      SecurityMutationSetAppLock;
  const factory SecurityMutationEvent.setBiometrics(bool enabled) =
      SecurityMutationSetBiometrics;
  const factory SecurityMutationEvent.setScreenPrivacy(bool enabled) =
      SecurityMutationSetScreenPrivacy;
  const factory SecurityMutationEvent.setCodesHidden(bool hidden) =
      SecurityMutationSetCodesHidden;
  const factory SecurityMutationEvent.setNextCodeShown(bool shown) =
      SecurityMutationSetNextCodeShown;
  const factory SecurityMutationEvent.setOnlineIcons(bool enabled) =
      SecurityMutationSetOnlineIcons;
  const factory SecurityMutationEvent.setCopyWhenHidden(bool enabled) =
      SecurityMutationSetCopyWhenHidden;
  const factory SecurityMutationEvent.setTapToCopy(bool enabled) =
      SecurityMutationSetTapToCopy;
  const factory SecurityMutationEvent.setAccountNameShown(bool shown) =
      SecurityMutationSetAccountNameShown;
  const factory SecurityMutationEvent.setAccountSort(String sort) =
      SecurityMutationSetAccountSort;
  const factory SecurityMutationEvent.setGridView(bool enabled) =
      SecurityMutationSetGridView;
  const factory SecurityMutationEvent.setThemeMode(String mode) =
      SecurityMutationSetThemeMode;
  const factory SecurityMutationEvent.setAccentColor(String color) =
      SecurityMutationSetAccentColor;
  const factory SecurityMutationEvent.setLocaleCode(String code) =
      SecurityMutationSetLocaleCode;
  const factory SecurityMutationEvent.reset() = SecurityMutationReset;
}
