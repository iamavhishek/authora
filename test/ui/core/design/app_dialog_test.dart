import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpTrigger(
  WidgetTester tester,
  void Function(bool result) onResult, {
  bool destructive = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light('emerald'),
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              final result = await showAppConfirmDialog(
                context,
                title: 'Move to Trash?',
                message: 'Move GitHub to Trash? You can restore it later.',
                confirmLabel: 'Move to Trash',
                cancelLabel: 'Cancel',
                destructive: destructive,
              );
              onResult(result);
            },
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
  testWidgets('confirming resolves true', (tester) async {
    bool? result;
    await _pumpTrigger(tester, (value) => result = value);

    expect(find.text('Move to Trash?'), findsOneWidget);
    expect(
      find.text('Move GitHub to Trash? You can restore it later.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Move to Trash'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(
      find.text('Move GitHub to Trash? You can restore it later.'),
      findsNothing,
    );
  });

  testWidgets('cancelling resolves false', (tester) async {
    bool? result;
    await _pumpTrigger(tester, (value) => result = value);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(result, isFalse);
  });

  testWidgets('dismissing resolves false', (tester) async {
    bool? result;
    await _pumpTrigger(tester, (value) => result = value);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(result, isFalse);
  });

  testWidgets('destructive confirmations use the error color', (tester) async {
    await _pumpTrigger(tester, (_) {});
    final scheme = Theme.of(tester.element(find.text('Cancel'))).colorScheme;

    final confirm = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Move to Trash'),
    );
    expect(confirm.style?.backgroundColor?.resolve({}), scheme.error);
    expect(confirm.style?.foregroundColor?.resolve({}), scheme.onError);
  });
}
