import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_action_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _sections = [
  AppActionSheetSection<String>(
    header: 'Manage',
    items: [
      AppActionSheetItem(
        id: 'edit',
        title: 'Edit',
        icon: LucideIcons.pencil,
      ),
      AppActionSheetItem(
        id: 'resync',
        title: 'Resync counter',
        icon: LucideIcons.refreshCw,
        selected: true,
        trailing: Icon(LucideIcons.check),
      ),
    ],
  ),
  AppActionSheetSection<String>(
    header: 'Danger',
    items: [
      AppActionSheetItem(
        id: 'trash',
        title: 'Trash',
        icon: LucideIcons.trash2,
        destructive: true,
      ),
    ],
  ),
];

Future<void> _pumpTrigger(WidgetTester tester, {double width = 800}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light('emerald'),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => showAppActionSheet<String>(
              context: context,
              title: 'GitHub',
              subtitle: 'dev@example.com',
              sections: _sections,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

void main() {
  for (final width in [390.0, 800.0]) {
    testWidgets('renders title, subtitle and section headers at $width', (
      tester,
    ) async {
      await _pumpTrigger(tester, width: width);

      expect(find.text('GitHub'), findsOneWidget);
      expect(find.text('dev@example.com'), findsOneWidget);
      expect(find.text('Manage'), findsOneWidget);
      expect(find.text('Danger'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tapping a row returns its id', (tester) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light('emerald'),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await showAppActionSheet<String>(
                  context: context,
                  title: 'GitHub',
                  sections: _sections,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trash'));
    await tester.pumpAndSettle();

    expect(find.text('Trash'), findsNothing);
    expect(result, 'trash');
  });

  testWidgets('destructive rows use the error color, safe rows do not', (
    tester,
  ) async {
    await _pumpTrigger(tester);
    final scheme = Theme.of(tester.element(find.text('Danger'))).colorScheme;

    expect(
      tester.widget<Text>(find.text('Trash')).style?.color,
      scheme.error,
    );
    expect(
      tester.widget<Text>(find.text('Edit')).style?.color,
      scheme.onSurface,
    );
  });

  testWidgets('a selected row uses the primary color and its trailing check', (
    tester,
  ) async {
    await _pumpTrigger(tester);
    final scheme = Theme.of(tester.element(find.text('Manage'))).colorScheme;

    expect(
      tester.widget<Text>(find.text('Resync counter')).style?.color,
      scheme.primary,
    );
    expect(find.byIcon(LucideIcons.check), findsOneWidget);
  });
}
