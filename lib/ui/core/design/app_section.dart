import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:material_ui/material_ui.dart';

/// A titled group of rows: the unit every list page is built from.
class AppSection extends StatelessWidget {
  const AppSection({
    super.key,
    this.title,
    required this.children,
    this.footer,
    this.notice,
    this.dividerIndent,
  });

  final String? title;
  final List<Widget> children;

  /// Muted explanation below the group.
  final String? footer;

  /// Shown between the title and the rows, so it is read before acting.
  final Widget? notice;
  final double? dividerIndent;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (title case final title?) AppSectionHeader(title),
      ?notice,
      AppGroup(
        footer: footer,
        dividerIndent: dividerIndent,
        children: children,
      ),
    ],
  );
}
