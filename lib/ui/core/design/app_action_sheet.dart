import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_section.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/core/design/app_tile.dart';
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

/// A titled group of rows: shown as one [AppSection].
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
  Widget? leading,
  required List<AppActionSheetSection<T>> sections,
}) => showAdaptivePopup<T>(
  context: context,
  builder: (popupContext) => AppSheet(
    title: title,
    subtitle: subtitle,
    leading: leading,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.s2,
      children: [
        for (final section in sections)
          AppSection(
            title: section.header,
            dividerIndent: section.items.any((item) => item.icon != null)
                ? null
                : Space.s2,
            children: [
              for (final item in section.items)
                _AppActionSheetRow<T>(item: item, popupContext: popupContext),
            ],
          ),
      ],
    ),
  ),
);

/// One option of [showAppChoiceSheet].
typedef AppChoice<T> = ({T value, String label});

/// Sheet for picking exactly one value. The current one is checked.
///
/// Used for settings that change rarely: the row shows the current value and
/// the options appear only when asked for.
Future<T?> showAppChoiceSheet<T>({
  required BuildContext context,
  required String title,
  required T selected,
  required List<AppChoice<T>> choices,
}) => showAppActionSheet<T>(
  context: context,
  title: title,
  sections: [
    AppActionSheetSection(
      items: [
        for (final choice in choices)
          AppActionSheetItem(
            id: choice.value,
            title: choice.label,
            selected: choice.value == selected,
            trailing: choice.value == selected
                ? Icon(
                    LucideIcons.check,
                    size: Sizes.iconMd,
                    color: context.scheme.primary,
                  )
                : null,
          ),
      ],
    ),
  ],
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
            trailing: item.trailing,
            onTap: select,
          )
        : AppTile.action(
            icon: item.icon,
            title: item.title,
            subtitle: item.subtitle,
            destructive: item.destructive,
            selected: item.selected,
            trailing: item.trailing,
            onTap: select,
          );
  }
}
