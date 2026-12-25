import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shared title / message / actions layout for confirmations.
///
/// Centered, unlike sheets: it interrupts, so it should not appear under the
/// thumb that is already tapping. Buttons are stacked at full width so long
/// labels always fit, and the button names the action instead of saying "OK".
class AppDialogScaffold extends StatelessWidget {
  const AppDialogScaffold({
    super.key,
    this.icon,
    required this.title,
    required this.message,
    this.note,
    required this.cancelLabel,
    required this.confirmLabel,
    required this.onCancel,
    required this.onConfirm,
    this.destructive = false,
    this.cancelKey,
    this.confirmKey,
  });

  final IconData? icon;
  final String title;
  final String message;

  /// Muted supporting line below [message].
  final String? note;

  final String cancelLabel;
  final String confirmLabel;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;
  final bool destructive;
  final Key? cancelKey;
  final Key? confirmKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Space.s3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icon case final icon?) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Icon(
                    icon,
                    size: Sizes.icon,
                    color: destructive
                        ? scheme.error
                        : context.colors.textSecondary,
                  ),
                ),
                const SizedBox(height: Space.s2),
              ],
              Semantics(
                header: true,
                child: Text(title, style: context.text.titleLarge),
              ),
              const SizedBox(height: Space.s1),
              Text(
                message,
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              if (note case final note?) ...[
                const SizedBox(height: Space.s2),
                Text(
                  note,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: Space.s3),
              FilledButton(
                key: confirmKey,
                style: destructive
                    ? FilledButton.styleFrom(
                        backgroundColor: scheme.error,
                        foregroundColor: scheme.onError,
                      )
                    : null,
                onPressed: onConfirm,
                child: Text(confirmLabel),
              ),
              const SizedBox(height: Space.s1),
              TextButton(
                key: cancelKey,
                onPressed: onCancel,
                child: Text(cancelLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows an [AppDialogScaffold] confirmation and resolves to the chosen action.
///
/// Returns false when the dialog is cancelled or dismissed.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? note,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
  IconData? icon,
  Key? confirmKey,
  Key? cancelKey,
}) async {
  final confirmed = await showDialog<bool>(
    context: popupNavigatorOf(context).context,
    useRootNavigator: false,
    builder: (dialogContext) => AppDialogScaffold(
      icon: icon,
      title: title,
      message: message,
      note: note,
      cancelLabel: cancelLabel,
      confirmLabel: confirmLabel,
      destructive: destructive,
      cancelKey: cancelKey,
      confirmKey: confirmKey,
      onCancel: () => Navigator.of(dialogContext).pop(false),
      onConfirm: () => Navigator.of(dialogContext).pop(true),
    ),
  );
  return confirmed ?? false;
}
