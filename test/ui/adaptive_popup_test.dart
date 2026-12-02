import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/app_theme.dart';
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
          theme: AppTheme.light('emerald'),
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
      // One style at every width: a floating card, no sheet, no drag handle.
      expect(find.byType(BottomSheet), findsNothing);
      final card = find.ancestor(
        of: find.text('Choose'),
        matching: find.byType(Material),
      );
      final rect = tester.getRect(card.first);
      expect(rect.width, lessThanOrEqualTo(440));
      expect(rect.bottom, lessThanOrEqualTo(800 - 16 + 0.5));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      expect(result, 'chosen');
    });
  }
}
