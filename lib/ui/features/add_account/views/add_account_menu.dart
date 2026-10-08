import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:flutter/material.dart';

enum AddAccountMethod { gallery, manual, scan }

class AddAccountMenu extends StatelessWidget {
  const AddAccountMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final background = theme.cardTheme.color ?? theme.colorScheme.surface;
    final foreground = theme.colorScheme.onSurface;
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomRight,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final action in [
                    (
                      method: AddAccountMethod.gallery,
                      label: l10n.addFromGallery,
                      icon: Icons.photo_library_outlined,
                    ),
                    (
                      method: AddAccountMethod.manual,
                      label: l10n.enterSetupKey,
                      icon: Icons.keyboard_alt_outlined,
                    ),
                    (
                      method: AddAccountMethod.scan,
                      label: l10n.scanQrCode,
                      icon: Icons.qr_code_rounded,
                    ),
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: Material(
                              color: background,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: IconButton(
                                tooltip: action.label,
                                onPressed: () =>
                                    Navigator.pop(context, action.method),
                                color: foreground,
                                icon: Icon(action.icon, size: 24),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Flexible(
                            child: TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, action.method),
                              style: TextButton.styleFrom(
                                backgroundColor: background,
                                foregroundColor: foreground,
                                minimumSize: const Size(0, 48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                textStyle: theme.textTheme.labelLarge,
                              ),
                              child: Text(
                                action.label,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  FloatingActionButton.extended(
                    heroTag: null,
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    label: Text(l10n.closeAction),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
