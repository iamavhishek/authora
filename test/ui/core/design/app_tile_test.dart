import 'package:authora/ui/core/design/app_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<void> _pumpTile(WidgetTester tester, AppTile tile) => tester.pumpWidget(
  MaterialApp(home: Scaffold(body: tile)),
);

void main() {
  testWidgets('AppTile.toggle fires onChanged when the switch is tapped', (
    tester,
  ) async {
    bool? changed;
    await _pumpTile(
      tester,
      AppTile.toggle(
        icon: LucideIcons.fingerprint,
        title: 'Biometrics',
        subtitle: 'Unlock with your fingerprint',
        value: false,
        onChanged: (value) => changed = value,
      ),
    );

    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(changed, isTrue);
  });

  testWidgets('AppTile.toggle does not fire when disabled', (tester) async {
    var calls = 0;
    await _pumpTile(
      tester,
      AppTile.toggle(
        icon: LucideIcons.fingerprint,
        title: 'Biometrics',
        value: true,
        enabled: false,
        onChanged: (_) => calls++,
      ),
    );

    await tester.tap(find.byType(Switch), warnIfMissed: false);
    await tester.pump();

    expect(calls, 0);
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(of: find.byType(Switch), matching: find.byType(Opacity))
          .first,
    );
    expect(opacity.opacity, .38);
  });

  testWidgets('AppTile.toggle opens on row tap and toggles independently', (
    tester,
  ) async {
    var opens = 0;
    bool? changed;
    await _pumpTile(
      tester,
      AppTile.toggle(
        key: const ValueKey('app-pin'),
        icon: LucideIcons.keyboard,
        title: 'Account label',
        subtitle: 'Manage your PIN',
        value: false,
        onOpen: () => opens++,
        onChanged: (value) => changed = value,
      ),
    );

    await tester.tap(find.text('Account label'));
    await tester.pump();
    expect(opens, 1);
    expect(changed, isNull);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('app-pin')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pump();
    expect(changed, isTrue);
    expect(opens, 1);
  });

  testWidgets('title-only row centers the icon with the title', (tester) async {
    await _pumpTile(
      tester,
      AppTile.action(
        icon: LucideIcons.pencil,
        title: 'Edit account',
        onTap: () {},
      ),
    );

    final iconRect = tester.getRect(find.byIcon(LucideIcons.pencil));
    final titleRect = tester.getRect(find.text('Edit account'));
    expect(
      iconRect.center.dy,
      moreOrLessEquals(titleRect.center.dy, epsilon: 0.5),
    );
  });

  testWidgets('AppTile.toggle puts the switch on the subtitle line', (
    tester,
  ) async {
    await _pumpTile(
      tester,
      AppTile.toggle(
        icon: LucideIcons.fingerprint,
        title: 'Screen lock or biometrics',
        subtitle:
            'Use your screen lock, fingerprint, or face to unlock Authora.',
        value: true,
        onChanged: (_) {},
      ),
    );

    final titleRect = tester.getRect(find.text('Screen lock or biometrics'));
    final switchRect = tester.getRect(find.byType(Switch));
    expect(switchRect.top, greaterThan(titleRect.bottom));
  });
}
