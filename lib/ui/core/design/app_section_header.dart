import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Muted sentence-case label placed above an [AppGroup].
class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: AppSpace.xs,
      bottom: AppSpace.sm,
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
