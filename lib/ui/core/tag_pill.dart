import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class TagPill extends StatelessWidget {
  const TagPill({
    super.key,
    required this.label,
    this.selected = false,
    this.icon,
    this.compact = false,
    this.minHeight = Sizes.touchMin,
    this.onTap,
  });
  final String label;
  final bool selected;
  final IconData? icon;
  final bool compact;
  final double minHeight;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    // Slate, not green: a filter is a state of the list, not an action.
    final foreground = selected ? colors.onSecondary : colors.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? colors.secondary : colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.sm),
          side: BorderSide(
            color: selected ? colors.secondary : colors.outlineVariant,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.sm),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: onTap == null ? Sizes.controlSm : minHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 12 : Space.s2,
                vertical: Space.s1,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null || selected) ...[
                    Icon(
                      icon ?? LucideIcons.check,
                      size: Sizes.iconSm,
                      color: foreground,
                    ),
                    const SizedBox(width: Space.s1),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      style: context.text.labelLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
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
