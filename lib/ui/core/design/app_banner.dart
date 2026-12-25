import 'package:authora/design_system/tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum AppBannerTone { info, warning, danger }

/// Inline notice. Info and warning share a neutral surface and differ by icon
/// and wording; only failures and real danger use red.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.title,
    this.icon,
    this.tone = AppBannerTone.warning,
    this.action,
  });

  final String message;
  final String? title;

  /// Overrides the tone's own icon when a more specific one exists.
  final IconData? icon;
  final AppBannerTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final danger = tone == AppBannerTone.danger;
    final toneIcon = switch (tone) {
      AppBannerTone.info => LucideIcons.info,
      AppBannerTone.warning => LucideIcons.triangleAlert,
      AppBannerTone.danger => LucideIcons.circleAlert,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: danger ? context.scheme.errorContainer : colors.bgSubtle,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.s2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.s2,
          children: [
            Icon(
              icon ?? toneIcon,
              size: Sizes.iconMd,
              color: danger ? context.scheme.error : colors.textPrimary,
            ),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?)
                      Text(title, style: context.text.labelLarge),
                    Text(
                      message,
                      style: context.text.bodyMedium?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ?action,
          ],
        ),
      ),
    );
  }
}
