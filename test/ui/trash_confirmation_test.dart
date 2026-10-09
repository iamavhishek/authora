import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/ui/features/home/views/trash_confirmation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  for (final choice in ['Move to Trash', 'Cancel', 'dismiss']) {
    testWidgets('trash requires explicit confirmation: $choice', (
      tester,
    ) async {
      bool? confirmed;
      await tester.pumpWidget(
        MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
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
      expect(find.text('Move to Trash?'), findsOneWidget);
      if (choice == 'dismiss') {
        await tester.tapAt(const Offset(5, 5));
      } else {
        await tester.tap(find.text(choice));
      }
      await tester.pumpAndSettle();
      expect(confirmed, choice == 'Move to Trash');
    });
  }
}
