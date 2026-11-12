import 'package:authora/ui/features/home/views/account_token_pair.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('next tap invokes next action without invoking current action', (
    tester,
  ) async {
    var currentTaps = 0;
    var nextTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GestureDetector(
            onTap: () => currentTaps++,
            child: AccountTokenPair(
              code: '123456',
              nextCode: '654321',
              kind: 'totp',
              hideCode: false,
              showNextCode: true,
              onNextTap: () => nextTaps++,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('654 321'));
    expect(nextTaps, 1);
    expect(currentTaps, 0);
    await tester.tap(find.text('123 456'));
    expect(currentTaps, 1);
  });

  testWidgets('disabled next tap does not copy current code', (tester) async {
    var currentTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GestureDetector(
            onTap: () => currentTaps++,
            child: const AccountTokenPair(
              code: '123456',
              nextCode: '654321',
              kind: 'totp',
              hideCode: false,
              showNextCode: true,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('654 321'));
    expect(currentTaps, 0);
  });
}
