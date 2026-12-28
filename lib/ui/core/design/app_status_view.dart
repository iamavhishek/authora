import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Centered picture, title, message and actions.
///
/// Used whenever a screen has one thing to say instead of a list: locked,
/// decrypting, empty, failed. It scrolls so large text never clips.
class AppStatusView extends StatelessWidget {
  const AppStatusView({
    super.key,
    this.leading,
    required this.title,
    this.message,
    this.children = const [],
  });

  final Widget? leading;
  final String title;
  final String? message;

  /// Notices and actions below the message, at full width.
  final List<Widget> children;

  static const double _maxWidth = 360;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(Space.s3),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (leading case final leading?) ...[
              Center(child: leading),
              const SizedBox(height: Space.s3),
            ],
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: context.text.titleLarge,
              ),
            ),
            if (message case final message?) ...[
              const SizedBox(height: Space.s1),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
            if (children.isNotEmpty) ...[
              const SizedBox(height: Space.s3),
              ...children,
            ],
          ],
        ),
      ),
    ),
  );
}
