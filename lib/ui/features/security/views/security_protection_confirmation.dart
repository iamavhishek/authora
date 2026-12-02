import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum SecurityProtection {
  deviceAuthentication,
  screenPrivacy,
  hiddenCodes,
  nextCode,
}

Future<void> changeSecurityProtection(
  BuildContext context, {
  required SecurityProtection protection,
  required bool enabled,
}) async {
  final exposesCodes = protection == SecurityProtection.nextCode
      ? enabled
      : !enabled;
  final l10n = context.l10n;
  final action = switch (protection) {
    SecurityProtection.hiddenCodes => l10n.protectionShowCodes,
    SecurityProtection.nextCode => l10n.protectionEnablePreview,
    _ => l10n.protectionDisable,
  };
  if (exposesCodes) {
    final confirmed = await showAppConfirmDialog(
      context,
      icon: LucideIcons.triangleAlert,
      title: switch (protection) {
        SecurityProtection.deviceAuthentication => l10n.disableDeviceAuthTitle,
        SecurityProtection.screenPrivacy => l10n.disableScreenPrivacyTitle,
        SecurityProtection.hiddenCodes => l10n.showCodesTitle,
        SecurityProtection.nextCode => l10n.showNextCodeTitle,
      },
      message: switch (protection) {
        SecurityProtection.deviceAuthentication => l10n.disableDeviceAuthBody,
        SecurityProtection.screenPrivacy =>
          defaultTargetPlatform == TargetPlatform.iOS
              ? l10n.disableScreenPrivacyIos
              : l10n.disableScreenPrivacyAndroid,
        SecurityProtection.hiddenCodes => l10n.showCodesBody,
        SecurityProtection.nextCode => l10n.showNextBody,
      },
      note: l10n.needVerifyIdentity,
      confirmLabel: action,
      cancelLabel: l10n.keepProtection,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
  }
  if (!context.mounted) return;
  context.read<SecurityMutationBloc>().add(
    switch (protection) {
      SecurityProtection.deviceAuthentication =>
        SecurityMutationEvent.setAppLock(enabled),
      SecurityProtection.screenPrivacy =>
        SecurityMutationEvent.setScreenPrivacy(enabled),
      SecurityProtection.hiddenCodes => SecurityMutationEvent.setCodesHidden(
        enabled,
      ),
      SecurityProtection.nextCode => SecurityMutationEvent.setNextCodeShown(
        enabled,
      ),
    },
  );
}
