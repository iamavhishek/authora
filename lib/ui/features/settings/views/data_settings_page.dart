import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class DataSettingsPage extends StatelessWidget {
  const DataSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPageShell(
    title: context.l10n.dataSection,
    content: (context, state) => [
      AppGroup(
        children: [
          AppTile.navigation(
            icon: LucideIcons.tag,
            title: context.l10n.manageTags,
            subtitle: context.l10n.manageTagsSubtitle,
            onTap: () => context.pushNamed(RouteNames.tags),
          ),
          AppTile.navigation(
            icon: LucideIcons.arrowDownUp,
            title: context.l10n.transferTitle,
            subtitle: context.l10n.transferSubtitle,
            onTap: () => context.pushNamed(RouteNames.transfer),
          ),
          AppTile.navigation(
            icon: LucideIcons.trash2,
            title: context.l10n.trashTitle,
            subtitle: context.l10n.trashSubtitle,
            onTap: () => context.pushNamed(RouteNames.trash),
          ),
        ],
      ),
    ],
  );
}
