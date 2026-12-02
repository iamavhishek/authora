import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> confirmMoveToTrash(BuildContext context, String issuer) async {
  final l10n = context.l10n;
  return showAppConfirmDialog(
    context,
    title: l10n.moveToTrashTitle,
    message: l10n.moveToTrashBody(issuer),
    confirmLabel: l10n.moveToTrashAction,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
}
