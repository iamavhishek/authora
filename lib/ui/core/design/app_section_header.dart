import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Muted sentence-case label placed above an [AppGroup].
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: Space.s1,
      bottom: Space.s1,
    ),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: context.text.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: context.colors.textSecondary,
        ),
      ),
    ),
  );
}
