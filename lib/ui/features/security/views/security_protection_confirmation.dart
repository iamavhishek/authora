import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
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
    final confirmed = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        final dialogL10n = dialogContext.l10n;
        return AlertDialog(
          icon: Icon(
            LucideIcons.triangleAlert,
            color: colors.error,
            size: 32,
          ),
          title: Text(
            switch (protection) {
              SecurityProtection.deviceAuthentication =>
                dialogL10n.disableDeviceAuthTitle,
              SecurityProtection.screenPrivacy =>
                dialogL10n.disableScreenPrivacyTitle,
              SecurityProtection.hiddenCodes => dialogL10n.showCodesTitle,
              SecurityProtection.nextCode => dialogL10n.showNextCodeTitle,
            },
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (protection) {
                  SecurityProtection.deviceAuthentication =>
                    dialogL10n.disableDeviceAuthBody,
                  SecurityProtection.screenPrivacy =>
                    defaultTargetPlatform == TargetPlatform.iOS
                        ? dialogL10n.disableScreenPrivacyIos
                        : dialogL10n.disableScreenPrivacyAndroid,
                  SecurityProtection.hiddenCodes => dialogL10n.showCodesBody,
                  SecurityProtection.nextCode => dialogL10n.showNextBody,
                },
              ),
              const SizedBox(height: 16),
              Text(
                dialogL10n.needVerifyIdentity,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogL10n.keepProtection),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(action),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) return;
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
