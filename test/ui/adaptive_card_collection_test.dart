import 'package:auth_app/ui/core/adaptive_card_collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
