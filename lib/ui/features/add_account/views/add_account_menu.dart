import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum AddAccountMethod { gallery, manual, scan }

class AddAccountMenu extends StatelessWidget {
  const AddAccountMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final colors = theme.colorScheme;
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Material(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: AppSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.xl,
                        AppSpace.md,
                        AppSpace.sm,
                        AppSpace.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.addAccount,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            tooltip: l10n.closeAction,
                            onPressed: () => context.pop(),
                            icon: const Icon(LucideIcons.x),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.lg,
                      ),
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
                              onTap: () => context.pop(action.method),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
