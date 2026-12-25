import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum _AppTileKind { toggle, navigation, value, action, info }

/// The single row used across the app.
///
/// Variants are selected through the named constructors. Every row shares the
/// same typography, height and disabled treatment. Icons are plain and muted:
/// they help the eye find a row, they are not decoration.
class AppTile extends StatelessWidget {
  const AppTile.toggle({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    required this.value,
    this.onChanged,
    this.onOpen,
    this.enabled = true,
  }) : _kind = _AppTileKind.toggle,
       onTap = null,
       trailingValue = null,
       trailing = null,
       destructive = false,
       selected = false;

  const AppTile.navigation({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailingValue,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.trailing,
  }) : _kind = _AppTileKind.navigation,
       value = false,
       onChanged = null,
       onOpen = null,
       selected = false;

  const AppTile.value({
    super.key,
    this.icon,
    this.leading,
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
       trailing = null,
       selected = false;

  const AppTile.action({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
    this.onTap,
    this.enabled = true,
    this.destructive = false,
    this.selected = false,
    this.trailing,
  }) : _kind = _AppTileKind.action,
       value = false,
       onChanged = null,
       onOpen = null,
       trailingValue = null;

  const AppTile.info({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    this.subtitle,
  }) : _kind = _AppTileKind.info,
       value = false,
       onChanged = null,
       onOpen = null,
       onTap = null,
       trailingValue = null,
       trailing = null,
       destructive = false,
       selected = false,
       enabled = true;

  final _AppTileKind _kind;
  final IconData? icon;

  /// Replaces [icon] when the row stands for something with its own picture,
  /// such as an account.
  final Widget? leading;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final VoidCallback? onOpen;
  final VoidCallback? onTap;
  final String? trailingValue;
  final Widget? trailing;
  final bool destructive;
  final bool selected;
  final bool enabled;

  bool get _disabled =>
      !enabled || (_kind == _AppTileKind.toggle && onChanged == null);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final error = context.scheme.error;
    final subtitle = this.subtitle;
    final trailing = _buildTrailing(context);
    final leading =
        this.leading ??
        (icon == null
            ? null
            : SizedBox(
                width: Sizes.icon,
                child: Icon(
                  icon,
                  size: Sizes.iconMd,
                  color: destructive ? error : colors.textSecondary,
                ),
              ));
    // A short title next to a long value (an email, a service name) shares the
    // width evenly instead of overflowing.
    final sharesWidth = _kind == _AppTileKind.value && subtitle == null;

    final onRowTap = _disabled
        ? null
        : _kind == _AppTileKind.toggle
        ? (onOpen ?? () => onChanged?.call(!value))
        : onTap;

    return Opacity(
      opacity: _disabled ? .38 : 1,
      child: InkWell(
        onTap: onRowTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Sizes.rowMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.s2,
              vertical: 12,
            ),
            child: Row(
              spacing: Space.s2,
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: context.text.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: destructive
                              ? error
                              : selected
                              ? context.scheme.primary
                              : colors.textPrimary,
                        ),
                      ),
                      // Never truncated: some subtitles carry security guidance.
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: context.text.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (trailing != null)
                  sharesWidth ? Expanded(child: trailing) : trailing,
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
      _AppTileKind.toggle => Semantics(
        label: title,
        child: Switch(value: value, onChanged: _disabled ? null : onChanged),
      ),
      _AppTileKind.navigation =>
        trailing ??
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.s1 / 2,
              children: [
                if (trailingValue case final value?)
                  Text(value, style: valueStyle),
                Icon(
                  LucideIcons.chevronRight,
                  size: Sizes.iconMd,
                  color: context.colors.textSecondary,
                ),
              ],
            ),
      _AppTileKind.value => Text(
        trailingValue!,
        textAlign: TextAlign.end,
        style: valueStyle,
      ),
      _AppTileKind.action => trailing,
      _AppTileKind.info => null,
    };
  }
}
