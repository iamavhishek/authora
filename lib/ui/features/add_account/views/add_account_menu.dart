import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AddAccountMethod { gallery, manual, scan }

/// Content of the add-account sheet (shown through `showAdaptivePopup`).
class AddAccountMenu extends StatelessWidget {
  const AddAccountMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSheet(
      title: l10n.addAccount,
      child: AppGroup(
        children: [
          for (final action in [
            (
              method: AddAccountMethod.scan,
              label: l10n.scanQrCode,
              hint: l10n.scanQrHint,
              icon: LucideIcons.scanQrCode,
            ),
            (
              method: AddAccountMethod.gallery,
              label: l10n.addFromGallery,
              hint: l10n.galleryQrHint,
              icon: LucideIcons.images,
            ),
            (
              method: AddAccountMethod.manual,
              label: l10n.enterSetupKey,
              hint: l10n.manualKeyHint,
              icon: LucideIcons.keyboard,
            ),
          ])
            AppTile.navigation(
              icon: action.icon,
              title: action.label,
              subtitle: action.hint,
              onTap: () => Navigator.of(context).pop(action.method),
            ),
        ],
      ),
    );
  }
}
