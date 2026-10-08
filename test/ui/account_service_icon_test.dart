import 'package:auth_app/ui/core/account_service_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simple_icons/simple_icons.dart';

void main() {
  testWidgets('matches numeric brands and normalized issuer names', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            AccountServiceIcon(issuer: '2FAS'),
            AccountServiceIcon(issuer: ' Git Hub '),
            AccountServiceIcon(issuer: 'Gmail'),
          ],
        ),
      ),
    );
    expect(find.byIcon(SimpleIcons.n2fas), findsOneWidget);
    expect(find.byIcon(SimpleIcons.github), findsOneWidget);
    expect(find.byIcon(SimpleIcons.google), findsOneWidget);
  });

  testWidgets('unknown and empty issuers have safe placeholders', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            AccountServiceIcon(issuer: 'Unknown custom service'),
            AccountServiceIcon(issuer: '  '),
          ],
        ),
      ),
    );
    expect(find.text('U'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark brand logos stay visible on a dark surface', (
    tester,
  ) async {
    final theme = ThemeData.dark();
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const AccountServiceIcon(issuer: 'GitHub'),
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(SimpleIcons.github));
    expect(icon.color, theme.colorScheme.onSurface);
  });
}
