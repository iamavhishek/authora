import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/security/views/security_protection_confirmation.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class CodesDisplaySettingsPage extends StatelessWidget {
  const CodesDisplaySettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPageShell(
    title: context.l10n.codesDisplaySection,
    content: (context, state) => [
      AppGroup(
        children: [
          AppTile.toggle(
            icon: LucideIcons.keyRound,
            color: Theme.of(context).colorScheme.secondary,
            title: context.l10n.hideCodes,
            subtitle: context.l10n.hideCodesSubtitle,
            value: state.hideCodes,
            onChanged: (value) => changeSecurityProtection(
              context,
              protection: SecurityProtection.hiddenCodes,
              enabled: value,
            ),
          ),
          AppTile.toggle(
            icon: LucideIcons.rotateCw,
            color: Theme.of(context).colorScheme.primary,
            title: context.l10n.showNextCode,
            subtitle: context.l10n.showNextCodeSubtitle,
            value: state.showNextCode,
            onChanged: (value) => changeSecurityProtection(
              context,
              protection: SecurityProtection.nextCode,
              enabled: value,
            ),
          ),
          AppTile.toggle(
            icon: LucideIcons.copy,
            color: Theme.of(context).colorScheme.primary,
            title: context.l10n.tapToCopySetting,
            subtitle: context.l10n.tapToCopySubtitle,
            value: state.tapToCopyEnabled,
            onChanged: (value) => context.read<SecurityMutationBloc>().add(
              SecurityMutationEvent.setTapToCopy(value),
            ),
          ),
          AppTile.toggle(
            icon: LucideIcons.user,
            color: Theme.of(context).colorScheme.primary,
            title: context.l10n.showAccountName,
            subtitle: context.l10n.showAccountNameSubtitle,
            value: state.showAccountName,
            onChanged: (value) => context.read<SecurityMutationBloc>().add(
              SecurityMutationEvent.setAccountNameShown(value),
            ),
          ),
        ],
      ),
    ],
  );
}
