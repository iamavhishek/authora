import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/features/security/views/biometric_setting.dart';
import 'package:authora/ui/features/security/views/device_lock_builder.dart';
import 'package:authora/ui/features/security/views/device_lock_notice.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:material_ui/material_ui.dart';

class SecuritySettingsPage extends StatelessWidget {
  const SecuritySettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPageShell(
    title: context.l10n.securitySection,
    content: (context, state) => [
      DeviceLockBuilder(
        builder: (context, hasDeviceLock) => AppGroup(
          footer: context.l10n.appLockExplanation,
          footerKey: const ValueKey('app-lock-explanation'),
          children: [
            // Without a screen lock there is nothing to unlock with, so hide
            // the row (unless already on, so it can still be turned off).
            if (hasDeviceLock || state.biometricUnlockEnabled)
              const BiometricSetting(),
          ],
        ),
      ),
      DeviceLockNotice(show: !state.biometricUnlockEnabled),
    ],
  );
}
