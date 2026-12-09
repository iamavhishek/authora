import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _AppTileKind { toggle, navigation, value, action, info }

/// The single row used across the app.
///
/// Variants are selected through the named constructors. Every row shares the
/// same typography, icon badge, height and disabled treatment.
class AppTile extends StatelessWidget {
  const AppTile.toggle({
    super.key,
    this.icon,
    this.color,
    required this.title,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.onOpen,
    this.enabled = true,
  }) : _kind = _AppTileKind.toggle,
       onTap = null,
       trailingValue = null,
       trailingOverride = null,
       destructive = false,
       selected = false;

  const AppTile.navigation({
    super.key,
    this.icon,
    this.color,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.trailingOverride,
  }) : _kind = _AppTileKind.navigation,
       value = false,
       onChanged = null,
       onOpen = null,
       selected = false;

  const AppTile.value({
    super.key,
    this.icon,
    this.color,
    required this.title,
    this.subtitle,
    required this.trailingValue,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
  }) : _kind = _AppTileKind.value,
       value = false,
       onChanged = null,
       onOpen = null,
       trailingOverride = null,
       selected = false;

  const AppTile.action({
    super.key,
    this.icon,
    this.color,
    required this.title,
    this.subtitle,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.selected = false,
    this.trailingOverride,
  }) : _kind = _AppTileKind.action,
       value = false,
       onChanged = null,
       onOpen = null,
       trailingValue = null;

  const AppTile.info({
    super.key,
    this.icon,
    this.color,
    required this.title,
    this.subtitle,
  }) : _kind = _AppTileKind.info,
       value = false,
       onChanged = null,
       onOpen = null,
       onTap = null,
       trailingValue = null,
       trailingOverride = null,
       destructive = false,
       selected = false,
       enabled = true;

  final _AppTileKind _kind;
  final IconData? icon;
  final Color? color;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onOpen;
  final VoidCallback? onTap;
  final String? trailingValue;
  final Widget? trailingOverride;
  final bool destructive;
  final bool selected;
  final bool enabled;

  bool get _disabled =>
      !enabled || (_kind == _AppTileKind.toggle && onChanged == null);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = destructive ? scheme.error : (color ?? scheme.primary);
    final titleStyle = context.text.titleMedium?.copyWith(
      color: destructive
          ? scheme.error
          : selected
          ? scheme.primary
          : context.colors.textPrimary,
    );
    final subtitleStyle = context.text.bodyMedium?.copyWith(
      color: context.colors.textSecondary,
    );
    final trailing = _kind == _AppTileKind.toggle
        ? Semantics(
            label: title,
            child: Switch(
              value: value,
              onChanged: _disabled ? null : onChanged,
            ),
          )
        : _buildTrailing(context);

    final titleWidget = Text(title, style: titleStyle);
    // Never truncate: some subtitles carry security guidance.
    final subtitleText = subtitle;
    final subtitleWidget = subtitleText == null
        ? null
        : Text(subtitleText, style: subtitleStyle);

    // With a subtitle, the title gets the full width and the trailing control
    // sits on the subtitle line. Without one, the control shares the title line.
    final Widget body;
    if (subtitleWidget == null) {
      body = Row(
        children: [
          Expanded(child: titleWidget),
          if (trailing != null) ...[
            const SizedBox(width: Space.s2),
            trailing,
          ],
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          titleWidget,
          // 4 px optical: title and subtitle read as one text block.
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: subtitleWidget),
              if (trailing != null) ...[
                const SizedBox(width: Space.s2),
                trailing,
              ],
            ],
          ),
        ],
      );
    }

    final onRowTap = _kind == _AppTileKind.toggle
        ? (_disabled ? null : (onOpen ?? () => onChanged?.call(!value)))
        : (_disabled ? null : onTap);

    return Opacity(
      opacity: _disabled ? .38 : 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Sizes.rowMin),
        child: InkWell(
          onTap: onRowTap,
          child: Padding(
            padding: const EdgeInsets.all(Space.s2),
            child: Row(
              // Title-only rows have no text block to top-align with, so the
              // icon, title and trailing control share one center line.
              crossAxisAlignment: subtitleWidget == null
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  AppIconBadge(icon: icon!, color: accent),
                  const SizedBox(width: Space.s2),
                ],
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget? _buildTrailing(BuildContext context) {
    final valueStyle = context.text.bodyMedium?.copyWith(
      color: context.colors.textSecondary,
    );
    return switch (_kind) {
      _AppTileKind.toggle => null,
      _AppTileKind.navigation =>
        trailingOverride ??
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingValue case final value?) ...[
                  Text(value, style: valueStyle),
                  const SizedBox(width: Space.s1),
                ],
                Icon(
                  LucideIcons.chevronRight,
                  size: Sizes.icon,
                  color: context.colors.textSecondary,
                ),
              ],
            ),
      _AppTileKind.value => Text(trailingValue!, style: valueStyle),
      _AppTileKind.action => trailingOverride,
      _AppTileKind.info => null,
    };
  }
}

/// 40×40 rounded icon badge tinted with the accent at 12 %.
class AppIconBadge extends StatelessWidget {
  const AppIconBadge({super.key, required this.icon, this.color});

  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: Sizes.controlMd,
      height: Sizes.controlMd,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(Radii.sm),
      ),
      child: Icon(icon, color: accent, size: Sizes.icon),
    );
  }
}
