import 'package:authora/ui/core/design/design_tokens.dart';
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
    final titleStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: destructive
          ? scheme.error
          : selected
          ? scheme.primary
          : scheme.onSurface,
    );
    final subtitleStyle = TextStyle(
      fontSize: 13,
      height: 1.35,
      color: scheme.onSurfaceVariant,
    );
    final content = <Widget>[
      if (icon != null) ...[
        AppIconBadge(icon: icon!, color: accent),
        const SizedBox(width: AppSpace.md),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: titleStyle),
            if (subtitle case final subtitle?) ...[
              const SizedBox(height: 2),
              // Never truncate: some subtitles carry security guidance.
              Text(subtitle, style: subtitleStyle),
            ],
          ],
        ),
      ),
    ];

    if (_kind == _AppTileKind.toggle) {
      final toggle = Semantics(
        label: title,
        child: Switch(
          value: value,
          onChanged: _disabled ? null : onChanged,
        ),
      );
      final rowTap = _disabled
          ? null
          : (onOpen ?? () => onChanged?.call(!value));
      return Opacity(
        opacity: _disabled ? .38 : 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: rowTap,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      AppSpace.lg,
                      AppSpace.sm,
                      AppSpace.lg,
                    ),
                    child: Row(children: content),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.lg),
                child: SizedBox(
                  height: 44,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (onOpen != null)
                        const VerticalDivider(
                          width: AppSpace.xl,
                          thickness: 1,
                          indent: AppSpace.sm,
                          endIndent: AppSpace.sm,
                        ),
                      toggle,
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final trailing = _buildTrailing(context);
    // 16 px on every side; the 56 px minimum covers the padding too, so a
    // one-line row is 56 px, not 88.
    Widget row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Row(
          children: [
            ...content,
            if (trailing != null) ...[
              const SizedBox(width: AppSpace.sm),
              trailing,
            ],
          ],
        ),
      ),
    );
    if (onTap != null) {
      row = InkWell(onTap: _disabled ? null : onTap, child: row);
    }
    return Opacity(opacity: _disabled ? .38 : 1, child: row);
  }

  Widget? _buildTrailing(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final valueStyle = TextStyle(
      fontSize: 14,
      color: scheme.onSurfaceVariant,
    );
    return switch (_kind) {
      _AppTileKind.toggle => Semantics(
        label: title,
        child: Switch(
          value: value,
          onChanged: _disabled ? null : onChanged,
        ),
      ),
      _AppTileKind.navigation =>
        trailingOverride ??
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (trailingValue case final value?) ...[
                  Text(value, style: valueStyle),
                  const SizedBox(width: AppSpace.xs),
                ],
                Icon(
                  LucideIcons.chevronRight,
                  size: 20,
                  color: scheme.onSurfaceVariant,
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
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Icon(icon, color: accent, size: 20),
    );
  }
}
