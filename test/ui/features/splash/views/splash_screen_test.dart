import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/features/splash/views/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget splash(VoidCallback onComplete, {bool reduceMotion = false}) =>
    MaterialApp(
      theme: AppTheme.light('coral'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: SplashScreen(onComplete: onComplete),
      ),
    );

void main() {
  testWidgets('completes once after the reveal and renders on a small screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var completions = 0;
    await tester.pumpWidget(splash(() => completions++));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(completions, 0);
    await tester.pump(const Duration(milliseconds: 700));
    expect(completions, 1);
    expect(find.text('Authora'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(completions, 1);
  });

  testWidgets('reduced motion completes without waiting for animation', (
    tester,
  ) async {
    var completions = 0;
    await tester.pumpWidget(
      splash(() => completions++, reduceMotion: true),
    );
    await tester.pump();
    expect(completions, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('disposing before completion does not call back', (tester) async {
    var completions = 0;
    await tester.pumpWidget(splash(() => completions++));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
    expect(completions, 0);
    expect(tester.takeException(), isNull);
  });
}
