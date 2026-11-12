import 'package:authora/core/l10n/l10n_helpers.dart';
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
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Material(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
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
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            action.icon,
                            color: colors.primary,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          action.label,
                          style: theme.textTheme.titleSmall,
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(action.hint),
                        ),
                        onTap: () => context.pop(action.method),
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
