import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class LanguageSettingsPage extends StatelessWidget {
  const LanguageSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selectedAccent = Theme.of(context).colorScheme.primary;
    return SettingsPageShell(
      title: l10n.languageSection,
      content: (context, state) => [
        AppSectionHeader(l10n.appLanguage),
        AppGroup(
          dividerIndent: Space.s2,
          footer: l10n.appLanguageSubtitle,
          children: [
            for (final option in [
              (code: 'system', label: l10n.languageSystem),
              (code: 'en', label: l10n.languageEnglish),
              (code: 'ne', label: l10n.languageNepali),
            ])
              AppTile.action(
                key: ValueKey('language-${option.code}'),
                title: option.label,
                selected: state.localeCode == option.code,
                trailingOverride: state.localeCode == option.code
                    ? Icon(LucideIcons.check, color: selectedAccent)
                    : null,
                onTap: () => context.read<SecurityMutationBloc>().add(
                  SecurityMutationEvent.setLocaleCode(option.code),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
