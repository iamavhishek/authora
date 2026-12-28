import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_prompt_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('validates, keeps the text after a failure, then returns it', (
    tester,
  ) async {
    String? result;
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await showAppPromptSheet(
                context: context,
                title: 'New tag',
                label: 'Tag name',
                requiredMessage: 'Enter a tag name',
                submitLabel: 'Create',
                onSubmit: (_) async => ++attempts == 1 ? 'Failed' : null,
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a tag name'), findsOneWidget);
    expect(attempts, 0);

    await tester.enterText(find.byType(TextFormField), ' Work ');
    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(find.text('Failed'), findsOneWidget);
    expect(find.text(' Work '), findsOneWidget);

    await tester.tap(find.text('Create'));
    await tester.pumpAndSettle();
    expect(result, 'Work');
    expect(find.text('New tag'), findsNothing);
  });
}
