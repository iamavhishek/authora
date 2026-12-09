import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('AppTile meets the tap target and contrast guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light('emerald'),
        home: Scaffold(
          body: AppTile.navigation(
            icon: LucideIcons.settings,
            title: 'Settings',
            subtitle: 'Manage the app',
            onTap: () {},
          ),
        ),
      ),
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
