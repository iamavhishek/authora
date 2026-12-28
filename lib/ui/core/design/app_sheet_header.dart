import 'package:authora/design_system/tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Title row of every sheet. The close button is always present: dragging
/// down or tapping outside also work, but nothing on screen says so.
class AppSheetHeader extends StatelessWidget {
  const AppSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.canClose = true,
    this.closeKey,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool canClose;
  final Key? closeKey;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Space.s2,
    children: [
      ?leading,
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: context.text.titleLarge),
            ),
            if (subtitle case final subtitle?)
              Text(
                subtitle,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
          ],
        ),
      ),
      IconButton(
        key: closeKey,
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: canClose ? () => Navigator.of(context).pop() : null,
        icon: const Icon(LucideIcons.x),
      ),
    ],
  );
}
