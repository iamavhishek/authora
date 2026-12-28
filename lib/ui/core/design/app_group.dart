import 'package:authora/design_system/tokens.dart';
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
  /// the row icon. Pass [Space.s2] for rows without icons.
  final double? dividerIndent;

  static const double _dividerIndent = Space.s2 + Sizes.icon + Space.s2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(Radii.md);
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
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: rows,
              ),
            ),
          ),
        ),
        if (footer case final footer?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.s2,
              Space.s1,
              Space.s2,
              0,
            ),
            child: Text(
              footer,
              key: footerKey,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
