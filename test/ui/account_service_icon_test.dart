import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/core/the_svg_icon_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Finder remoteIcon(String slug, [Brightness brightness = Brightness.light]) =>
    find.byKey(
      ValueKey(
        'service-icon-${TheSvgIconCatalog.imageUrl(slug, slug, brightness)}',
      ),
    );

void main() {
  test('legacy slugs map to the new catalog', () {
    expect(TheSvgIconCatalog.resolve('n1password'), '1password');
    expect(
      TheSvgIconCatalog.resolve('amazonwebservices'),
      'amazon-web-services',
    );
  });
  testWidgets('custom logo overrides automatic issuer matching', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AccountServiceIcon(
          issuer: 'GitHub',
          iconSlug: 'google',
          onlineEnabled: true,
        ),
      ),
    );
    expect(remoteIcon('google'), findsOneWidget);
    expect(remoteIcon('github'), findsNothing);
  });
  testWidgets('matches numeric brands and normalized issuer names', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Column(
          children: [
            AccountServiceIcon(issuer: '1Password', onlineEnabled: true),
            AccountServiceIcon(issuer: ' Git Hub ', onlineEnabled: true),
            AccountServiceIcon(issuer: 'Gmail', onlineEnabled: true),
          ],
        ),
      ),
    );
    expect(remoteIcon('1password'), findsOneWidget);
    expect(remoteIcon('github'), findsOneWidget);
    expect(remoteIcon('google'), findsOneWidget);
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
        home: const AccountServiceIcon(issuer: 'GitHub', onlineEnabled: true),
      ),
    );
    expect(remoteIcon('github', Brightness.dark), findsOneWidget);
  });
  testWidgets('online icons default to off even for a known provider', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: AccountServiceIcon(issuer: 'GitHub')),
    );
    expect(remoteIcon('github'), findsNothing);
    expect(find.byType(FutureBuilder<String?>), findsNothing);
    expect(find.text('G'), findsOneWidget);
  });

  testWidgets('turning online icons off removes the remote loader', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AccountServiceIcon(issuer: 'GitHub', onlineEnabled: true),
      ),
    );
    expect(remoteIcon('github'), findsOneWidget);
    await tester.pumpWidget(
      const MaterialApp(
        home: AccountServiceIcon(issuer: 'GitHub'),
      ),
    );
    expect(remoteIcon('github'), findsNothing);
    expect(find.byType(FutureBuilder<String?>), findsNothing);
    expect(find.text('G'), findsOneWidget);
  });
}
