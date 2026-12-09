import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Centered illustration, title and message used by every empty list.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.s3),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: Space.s10,
              height: Space.s10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: scheme.primaryContainer,
              ),
              child: Icon(icon, size: Sizes.controlMd, color: scheme.primary),
            ),
            const SizedBox(height: Space.s3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.text.titleLarge,
            ),
            const SizedBox(height: Space.s1),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
