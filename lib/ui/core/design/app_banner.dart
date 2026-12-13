import 'package:authora/design_system/tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

enum AppBannerTone { info, warning, danger }

/// Inline notice: tinted card with an icon and text. Status is conveyed by
/// icon and wording as well as color.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = AppBannerTone.warning,
  });

  final String message;
  final String? title;
  final AppBannerTone tone;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final colors = context.colors;
    final (Color accent, IconData icon) = switch (tone) {
      AppBannerTone.info => (scheme.primary, LucideIcons.info),
      AppBannerTone.warning => (colors.warning, LucideIcons.triangleAlert),
      AppBannerTone.danger => (scheme.error, LucideIcons.circleAlert),
    };
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            accent.withValues(alpha: .12),
            scheme.surface,
          ),
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Space.s2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.s2,
            children: [
              Icon(icon, color: accent),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title case final title?)
                      Text(title, style: context.text.titleMedium),
                    Text(
                      message,
                      style: context.text.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
