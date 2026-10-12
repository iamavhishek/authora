import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/features/add_account/views/add_account_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  testWidgets(
    'floating actions fit a narrow screen and return the chosen method',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      AddAccountMethod? selected;
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light('emerald'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => Builder(
                  builder: (context) => Scaffold(
                    body: TextButton(
                      onPressed: () async {
                        selected = await showDialog<AddAccountMethod>(
                          context: context,
                          builder: (_) => const AddAccountMenu(),
                        );
                      },
                      child: const Text('Open'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemButton), findsNothing);
      expect(find.byIcon(LucideIcons.images), findsOneWidget);
      expect(find.byIcon(LucideIcons.keyboard), findsOneWidget);
      expect(find.byIcon(LucideIcons.scanQrCode), findsOneWidget);
      expect(find.byIcon(LucideIcons.x), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byIcon(LucideIcons.scanQrCode));
      await tester.pumpAndSettle();
      expect(selected, AddAccountMethod.scan);
    },
  );
}
