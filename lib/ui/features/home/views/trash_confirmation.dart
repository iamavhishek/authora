import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

Future<bool> confirmMoveToTrash(BuildContext context, String issuer) async =>
    await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        return AlertDialog(
          title: Text(l10n.moveToTrashTitle),
          content: Text(l10n.moveToTrashBody(issuer)),
          actions: [
            TextButton(
              onPressed: () => dialogContext.pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => dialogContext.pop(true),
              child: Text(l10n.moveToTrashAction),
            ),
          ],
        );
      },
    ) ??
    false;
