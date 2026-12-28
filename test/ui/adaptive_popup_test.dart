import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final width in [390.0, 600.0, 1200.0]) {
    testWidgets('popup uses the correct surface at width $width', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      String? result;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showAdaptivePopup<String>(
                    context: context,
                    builder: (overlayContext) => TextButton(
                      onPressed: () => Navigator.pop(overlayContext, 'chosen'),
                      child: const Text('Choose'),
                    ),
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
      final phone = width < 600;
      expect(
        find.byType(BottomSheet),
        phone ? findsOneWidget : findsNothing,
      );
      final card = tester.getRect(
        phone
            ? find.byType(BottomSheet)
            : find
                  .ancestor(
                    of: find.text('Choose'),
                    matching: find.byType(Material),
                  )
                  .at(1),
      );
      if (phone) {
        expect(card.bottom, 800);
        expect(card.width, width);
      } else {
        expect(card.center, Offset(width / 2, 400));
        expect(card.width, lessThanOrEqualTo(440));
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      expect(result, 'chosen');
    });
  }

  testWidgets('the main action stays above the keyboard', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAdaptivePopup<void>(
                context: context,
                builder: (_) => AppSheet(
                  title: 'Title',
                  action: FilledButton(
                    onPressed: () {},
                    child: const Text('Save'),
                  ),
                  child: const SizedBox(height: 900),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Save')).bottom, lessThan(340));
    expect(tester.getRect(find.text('Title')).top, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
