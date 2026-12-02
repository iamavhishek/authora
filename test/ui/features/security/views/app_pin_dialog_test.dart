import 'package:authora/data/services/app_pin_service.dart';
import 'package:authora/ui/features/security/views/app_pin_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _digits(WidgetTester tester, String pin) async {
  for (final digit in pin.split('')) {
    await tester.tap(find.byKey(ValueKey('pin-digit-$digit')));
    await tester.pump();
  }
}

Future<void> _open(
  WidgetTester tester,
  AppPinDialog dialog,
  void Function(String?) onResult, {
  bool settle = true,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              onResult(
                await showDialog<String>(
                  context: context,
                  builder: (_) => dialog,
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
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }
}

void main() {
  testWidgets('setup confirms six digits and never opens a text keyboard', (
    tester,
  ) async {
    String? saved;
    await _open(
      tester,
      const AppPinDialog(creating: true),
      (pin) => saved = pin,
    );
    expect(find.byType(TextField), findsNothing);
    await _digits(tester, '174829');
    expect(find.text('Confirm your PIN'), findsOneWidget);
    expect(saved, isNull);
    await _digits(tester, '111111');
    expect(find.text('PINs do not match. Try again.'), findsOneWidget);
    await _digits(tester, '174829');
    await tester.pumpAndSettle();
    expect(saved, '174829');
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('backspace and cancel never save a partial PIN', (tester) async {
    final semantics = tester.ensureSemantics();
    String? saved;
    await _open(
      tester,
      const AppPinDialog(creating: true),
      (pin) => saved = pin,
    );
    await _digits(tester, '174');
    await tester.ensureVisible(find.byKey(const ValueKey('pin-backspace')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('pin-backspace')));
    await tester.pump();
    expect(find.bySemanticsLabel('2 of 6 PIN digits entered'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('pin-cancel')));
    await tester.tap(find.byKey(const ValueKey('pin-cancel')));
    await tester.pumpAndSettle();
    expect(saved, isNull);
    expect(find.byType(AppPinDialog), findsNothing);
    semantics.dispose();
  });

  testWidgets(
    'verification uses the keypad, blocks retry during lockout and returns no PIN',
    (tester) async {
      String? result;
      var calls = 0;
      await _open(
        tester,
        AppPinDialog(
          verify: (pin) async {
            calls++;
            return calls == 1
                ? const PinVerification(false, retryAfter: Duration(seconds: 2))
                : PinVerification(pin == '174829');
          },
        ),
        (value) => result = value,
      );
      await _digits(tester, '111111');
      expect(find.text('Too many attempts. Try again in 2s.'), findsOneWidget);
      expect(
        tester
            .widget<TextButton>(find.byKey(const ValueKey('pin-digit-1')))
            .onPressed,
        isNull,
      );
      await tester.pump(const Duration(seconds: 2));
      await _digits(tester, '174829');
      await tester.pumpAndSettle();
      expect(result, 'verified');
      expect(find.byType(TextField), findsNothing);
    },
  );

  testWidgets(
    'shows the lockout countdown on open without an incorrect message',
    (tester) async {
      await _open(
        tester,
        AppPinDialog(
          lockRemaining: () async => const Duration(seconds: 90),
          verify: (_) async =>
              const PinVerification(false, retryAfter: Duration(seconds: 90)),
        ),
        (_) {},
        settle: false,
      );
      expect(
        find.text('Too many attempts. Try again in 1m 30s.'),
        findsOneWidget,
      );
      expect(find.text('Incorrect PIN. Try again.'), findsNothing);
      expect(
        tester
            .widget<TextButton>(find.byKey(const ValueKey('pin-digit-1')))
            .onPressed,
        isNull,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.text('Too many attempts. Try again in 1m 29s.'),
        findsOneWidget,
      );
      // Dispose the dialog so the periodic countdown timer is cancelled.
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('a blocked result shows only the countdown, never incorrect', (
    tester,
  ) async {
    await _open(
      tester,
      AppPinDialog(
        lockRemaining: () async => Duration.zero,
        verify: (_) async =>
            const PinVerification(false, retryAfter: Duration(seconds: 90)),
      ),
      (_) {},
    );
    await _digits(tester, '111111');
    expect(
      find.text('Too many attempts. Try again in 1m 30s.'),
      findsOneWidget,
    );
    expect(find.text('Incorrect PIN. Try again.'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('countdown ending clears the stale error and re-enables digits', (
    tester,
  ) async {
    await _open(
      tester,
      AppPinDialog(
        lockRemaining: () async => const Duration(seconds: 2),
        verify: (_) async => const PinVerification(false),
      ),
      (_) {},
      settle: false,
    );
    expect(find.text('Too many attempts. Try again in 2s.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('Too many attempts'), findsNothing);
    expect(find.text('Incorrect PIN. Try again.'), findsNothing);
    expect(
      tester
          .widget<TextButton>(find.byKey(const ValueKey('pin-digit-1')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
    'an interrupted verification clears digits and shows unavailable',
    (
      tester,
    ) async {
      await _open(
        tester,
        AppPinDialog(
          verify: (_) async => const PinVerification(false, interrupted: true),
        ),
        (_) {},
      );
      await _digits(tester, '174829');
      expect(
        find.text('Could not verify or save the PIN. Please try again.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<TextButton>(find.byKey(const ValueKey('pin-digit-1')))
            .onPressed,
        isNotNull,
      );
    },
  );

  testWidgets('keypad fits a small screen with larger text', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(tester, const AppPinDialog(creating: true), (_) {});
    await tester.ensureVisible(find.byKey(const ValueKey('pin-digit-0')));
    await tester.tap(find.byKey(const ValueKey('pin-digit-0')));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
