import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/online_icons_toggle.dart';
import 'package:authora/ui/features/security/views/security_protection_confirmation.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class PrivacySettingsPage extends StatelessWidget {
  const PrivacySettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPageShell(
    title: context.l10n.privacySection,
    content: (context, state) => [
      AppGroup(
        children: [
          OnlineIconsToggle(
            title: context.l10n.onlineServiceIcons,
            description: context.l10n.onlineServiceIconsDescription,
            enabled: state.onlineIconsEnabled,
            onChanged: (value) => context.read<SecurityMutationBloc>().add(
              SecurityMutationEvent.setOnlineIcons(value),
            ),
          ),
          AppTile.toggle(
            icon: LucideIcons.eyeOff,
            color: Theme.of(context).colorScheme.tertiary,
            title: context.l10n.screenPrivacy,
            subtitle: localizedScreenPrivacyDescription(context.l10n),
            value: state.screenPrivacyEnabled,
            onChanged: !SecurityService.supportsScreenPrivacy
                ? null
                : (value) => changeSecurityProtection(
                    context,
                    protection: SecurityProtection.screenPrivacy,
                    enabled: value,
                  ),
          ),
        ],
      ),
    ],
  );
}
