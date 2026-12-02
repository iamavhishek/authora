import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/ui/features/home/views/trash_confirmation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  final l10n = AppLocalizationsEn();
  for (final choice in [l10n.moveToTrashAction, l10n.cancel, 'dismiss']) {
    testWidgets('trash requires explicit confirmation: $choice', (
      tester,
    ) async {
      bool? confirmed;
      await tester.pumpWidget(
        MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () async =>
                          confirmed = await confirmMoveToTrash(
                            context,
                            'GitHub',
                          ),
                      child: const Text('Trash'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Trash'));
      await tester.pumpAndSettle();
      expect(confirmed, isNull);
      expect(find.text(l10n.moveToTrashTitle), findsOneWidget);
      if (choice == 'dismiss') {
        await tester.tapAt(const Offset(5, 5));
      } else {
        await tester.tap(find.text(choice));
      }
      await tester.pumpAndSettle();
      expect(confirmed, choice == l10n.moveToTrashAction);
    });
  }
}
