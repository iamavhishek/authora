import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Rounded card that groups related rows, with an optional footer caption.
class AppGroup extends StatelessWidget {
  const AppGroup({
    super.key,
    required this.children,
    this.footer,
    this.footerKey,
    this.dividerIndent,
  });

  final List<Widget> children;
  final String? footer;
  final Key? footerKey;

  /// Left inset of the hairlines; defaults to aligning with text that follows
  /// a 40 px icon badge. Pass [AppSpace.lg] for rows without icons.
  final double? dividerIndent;

  static const double _dividerIndent = AppSpace.lg + 40 + AppSpace.md;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const radius = BorderRadius.all(Radius.circular(AppRadius.card));
    final rows = <Widget>[];
    for (var index = 0; index < children.length; index++) {
      if (index > 0) {
        rows.add(Divider(height: 1, indent: dividerIndent ?? _dividerIndent));
      }
      rows.add(children[index]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color:
                theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow,
            borderRadius: radius,
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Column(children: rows),
          ),
        ),
        if (footer case final footer?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.sm,
              AppSpace.sm,
              AppSpace.sm,
              0,
            ),
            child: Text(
              footer,
              key: footerKey,
              style: TextStyle(
                fontSize: 12,
                height: 1.4,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
