import 'package:authora/ui/core/adaptive_card_collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('grid grows and shrinks when tags change inside a card', (
    tester,
  ) async {
    final hasTags = ValueNotifier(false);
    addTearDown(hasTags.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdaptiveCardCollection(
            grid: true,
            itemCount: 2,
            itemBuilder: (_, index) => Card(
              key: ValueKey(index),
              margin: EdgeInsets.zero,
              child: Stack(
                fit: StackFit.passthrough,
                children: [
                  InkWell(
                    onTap: () {},
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 100),
                        if (index == 0)
                          ValueListenableBuilder<bool>(
                            valueListenable: hasTags,
                            builder: (_, tags, _) => tags
                                ? const SizedBox(
                                    height: 30,
                                    child: Text('#tag'),
                                  )
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    hasTags.value = true;
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const ValueKey(0))).height, 130);
    expect(tester.getSize(find.byKey(const ValueKey(1))).height, 130);
    hasTags.value = false;
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const ValueKey(0))).height, 100);
    expect(tester.getSize(find.byKey(const ValueKey(1))).height, 100);
  });
  testWidgets('grid cards with LayoutBuilder match the tallest card', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AdaptiveCardCollection(
            grid: true,
            itemCount: 2,
            itemBuilder: (_, index) => Card(
              key: ValueKey(index),
              margin: EdgeInsets.zero,
              child: LayoutBuilder(
                builder: (_, _) => SizedBox(height: index == 0 ? 100 : 160),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const ValueKey(0))).height, 160);
    expect(tester.getSize(find.byKey(const ValueKey(1))).height, 160);
  });
}
