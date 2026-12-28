import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/design/app_sheet_header.dart';
import 'package:material_ui/material_ui.dart';

/// Layout of every popup opened with `showAdaptivePopup`.
///
/// The title and the main action stay put while the content between them
/// scrolls, so the way forward and the way out are always on screen, also with
/// the keyboard open.
class AppSheet extends StatelessWidget {
  const AppSheet({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.child,
    this.action,
    this.scrollable = true,
    this.canClose = true,
    this.closeKey,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget child;

  /// The one main button, at full width.
  final Widget? action;

  /// Turn off when [child] scrolls by itself, such as a grid.
  final bool scrollable;

  /// Disables the close button while work is in progress.
  final bool canClose;
  final Key? closeKey;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AppSheetHeader(
        title: title,
        subtitle: subtitle,
        leading: leading,
        canClose: canClose,
        closeKey: closeKey,
      ),
      SizedBox(height: subtitle == null ? Space.s1 : Space.s2),
      Flexible(
        child: scrollable ? SingleChildScrollView(child: child) : child,
      ),
      if (action case final action?) ...[
        const SizedBox(height: Space.s2),
        action,
      ],
    ],
  );
}
