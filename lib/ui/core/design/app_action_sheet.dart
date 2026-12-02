import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// One selectable row inside an [AppActionSheetSection].
///
/// The [id] is returned by [showAppActionSheet] when the row is tapped.
class AppActionSheetItem<T> {
  const AppActionSheetItem({
    required this.id,
    required this.title,
    this.subtitle,
    this.icon,
    this.destructive = false,
    this.navigation = false,
    this.selected = false,
    this.trailing,
  });

  /// Value returned when this row is chosen.
  final T id;

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Draws the row in the error color, for actions that destroy data.
  final bool destructive;

  /// Uses [AppTile.navigation] (chevron) instead of a plain action row.
  final bool navigation;

  /// Highlights a current choice with the primary color.
  final bool selected;

  /// Replaces the trailing widget, for example a check mark on the chosen row.
  final Widget? trailing;
}

/// A titled group of rows: optional [AppSectionHeader] + [AppGroup].
class AppActionSheetSection<T> {
  const AppActionSheetSection({this.header, required this.items});

  final String? header;
  final List<AppActionSheetItem<T>> items;
}

/// Bottom sheet (dialog at 600 dp and wider) with a title and grouped actions.
///
/// Resolves to the [AppActionSheetItem.id] of the tapped row, or null when the
/// sheet is dismissed.
Future<T?> showAppActionSheet<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  required List<AppActionSheetSection<T>> sections,
}) => showAdaptivePopup<T>(
  context: context,
  builder: (popupContext) {
    final theme = Theme.of(popupContext);
    final scheme = theme.colorScheme;
    final children = <Widget>[];
    for (var index = 0; index < sections.length; index++) {
      final section = sections[index];
      if (index > 0) children.add(const SizedBox(height: AppSpace.xl));
      if (section.header case final header?) {
        children.add(AppSectionHeader(header));
      }
      children.add(
        AppGroup(
          dividerIndent: section.items.any((item) => item.icon != null)
              ? null
              : AppSpace.lg,
          children: [
            for (final item in section.items)
              _AppActionSheetRow<T>(item: item, popupContext: popupContext),
          ],
        ),
      );
    }
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
              IconButton(
                tooltip: MaterialLocalizations.of(popupContext)
                    .closeButtonTooltip,
                onPressed: () => Navigator.of(popupContext).pop(),
                icon: const Icon(LucideIcons.x),
              ),
            ],
          ),
          if (subtitle case final subtitle?) ...[
            const SizedBox(height: AppSpace.xs),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                height: 1.35,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          ...children,
        ],
      ),
    );
  },
);

class _AppActionSheetRow<T> extends StatelessWidget {
  const _AppActionSheetRow({required this.item, required this.popupContext});

  final AppActionSheetItem<T> item;

  /// Context of the popup, used to pop it with the chosen id.
  final BuildContext popupContext;

  @override
  Widget build(BuildContext context) {
    void select() => Navigator.of(popupContext).pop(item.id);
    return item.navigation
        ? AppTile.navigation(
            icon: item.icon,
            title: item.title,
            subtitle: item.subtitle,
            destructive: item.destructive,
            trailingOverride: item.trailing,
            onTap: select,
          )
        : AppTile.action(
            icon: item.icon,
            title: item.title,
            subtitle: item.subtitle,
            destructive: item.destructive,
            selected: item.selected,
            trailingOverride: item.trailing,
            onTap: select,
          );
  }
}
