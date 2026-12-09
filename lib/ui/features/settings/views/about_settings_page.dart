import 'package:authora/core/app_version.dart';
import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class AboutSettingsPage extends StatelessWidget {
  const AboutSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsPageShell(
      title: l10n.aboutSection,
      content: (context, state) => [
        AppGroup(
          children: [
            AppTile.info(
              icon: LucideIcons.lockKeyhole,
              title: l10n.localEncryptedStorage,
              subtitle: l10n.localEncryptedStorageSubtitle,
            ),
            AppTile.info(
              icon: LucideIcons.signature,
              title: l10n.brandIconsCredit,
              subtitle: 'The SVG · https://thesvg.org/',
            ),
            FutureBuilder<String>(
              future: appVersion,
              builder: (context, snapshot) {
                final version = snapshot.data;
                return AppTile.info(
                  icon: LucideIcons.info,
                  title: l10n.appTitle,
                  subtitle: l10n.versionNumber(
                    version == null || version.isEmpty ? '…' : version,
                  ),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
