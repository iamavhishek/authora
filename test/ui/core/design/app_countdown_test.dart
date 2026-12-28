import 'dart:io';

import 'package:authora/l10n/localizations.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_countdown.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the countdown keeps its size while the seconds change', (
    tester,
  ) async {
    // The test font has equal-width digits; the app's font does not.
    final bytes = File('assets/fonts/ClarityCity-Variable.ttf')
        .readAsBytesSync();
    final loader = FontLoader(
      AppTheme.light().textTheme.labelMedium!.fontFamily!,
    )..addFont(Future.value(ByteData.sublistView(bytes)));
    await tester.runAsync(loader.load);

    for (final locale in AppLocalizations.supportedLocales) {
      final sizes = <Size>{};
      for (var seconds = 60; seconds >= 0; seconds--) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            locale: locale,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Center(
              child: AppCountdown(seconds: seconds, progress: seconds / 60),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        sizes.add(tester.getSize(find.byType(AppCountdown)));
        // Every number fits the space kept for it.
        final text = tester.renderObject<RenderBox>(find.byType(Text));
        expect(
          text.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(text.size.width),
        );
      }
      expect(sizes, hasLength(1), reason: '$locale');
    }
  });
}
