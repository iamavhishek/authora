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
      expect(find.byType(Dialog), width >= 600 ? findsOneWidget : findsNothing);
      expect(
        find.byType(BottomSheet),
        width < 600 ? findsOneWidget : findsNothing,
      );
      if (width >= 600) {
        expect(
          tester
              .getSize(
                find
                    .descendant(
                      of: find.byType(Dialog),
                      matching: find.byType(Material),
                    )
                    .first,
              )
              .width,
          lessThanOrEqualTo(440),
        );
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Choose'));
      await tester.pumpAndSettle();
      expect(result, 'chosen');
    });
  }
}
