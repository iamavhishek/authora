import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';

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
  final action = switch (protection) {
    SecurityProtection.hiddenCodes => 'Show codes',
    SecurityProtection.nextCode => 'Enable preview',
    _ => 'Disable',
  };
  if (exposesCodes) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(dialogContext).colorScheme;
        return AlertDialog(
          icon: Icon(
            Icons.warning_amber_rounded,
            color: colors.error,
            size: 32,
          ),
          title: Text(
            switch (protection) {
              SecurityProtection.deviceAuthentication =>
                'Disable device authentication?',
              SecurityProtection.screenPrivacy => 'Disable screen privacy?',
              SecurityProtection.hiddenCodes => 'Show verification codes?',
              SecurityProtection.nextCode => 'Show the next code?',
            },
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                switch (protection) {
                  SecurityProtection.deviceAuthentication => 'Anyone with access to your unlocked phone could open Tokn and access your accounts without verifying their identity. Your account vault will no longer require device authentication.',
                  SecurityProtection.screenPrivacy =>
                    defaultTargetPlatform == TargetPlatform.iOS
                        ? 'Your verification codes and account details may become visible in app-switcher previews.'
                        : 'Your verification codes and account details may become visible in screenshots, screen recordings and app-switcher previews.',
                  SecurityProtection.hiddenCodes => 'Your current verification codes will be visible instead of masked. Someone looking at your screen could read and use a code before it expires.',
                  SecurityProtection.nextCode => 'Tokn will preview the upcoming verification code before it becomes active. Someone looking at your screen could read it and use it when its turn begins.',
                },
              ),
              const SizedBox(height: 16),
              Text(
                'You will need to verify your identity to continue.',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep protection'),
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
