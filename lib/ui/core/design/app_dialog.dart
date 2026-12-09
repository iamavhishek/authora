import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Shared title / message / actions layout for confirmations.
///
/// Cancel is a text button on the left, the primary action a filled button on
/// the right. Destructive confirmations use the error color.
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
    return AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.lg),
      ),
      icon: icon == null ? null : Icon(icon, size: Sizes.iconLg),
      iconColor: destructive ? scheme.error : scheme.primary,
      title: Text(title),
      titlePadding: const EdgeInsets.fromLTRB(
        Space.s3,
        Space.s3,
        Space.s3,
        0,
      ),
      contentPadding: const EdgeInsets.fromLTRB(
        Space.s3,
        Space.s2,
        Space.s3,
        0,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          if (note case final note?) ...[
            const SizedBox(height: Space.s2),
            Text(
              note,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(
        Space.s3,
        Space.s1,
        Space.s3,
        Space.s3,
      ),
      actionsAlignment: MainAxisAlignment.end,
      actions: [
        TextButton(
          key: cancelKey,
          onPressed: onCancel,
          child: Text(cancelLabel),
        ),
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
      ],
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
  bool useRootNavigator = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    useRootNavigator: useRootNavigator,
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
