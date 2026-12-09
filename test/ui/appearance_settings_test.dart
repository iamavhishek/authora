import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/appearance_settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/security_mutation_sync.dart';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

Future<void> _pumpAppearance(
  WidgetTester tester,
  _MockSecurityRepository security, {
  Locale locale = const Locale('en'),
  Size size = const Size(800, 1600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  when(security.hasDeviceLock).thenAnswer((_) async => true);
  when(() => security.setScreenPrivacyEnabled(any())).thenAnswer((_) async {});
  await tester.pumpWidget(
    RepositoryProvider<SecurityRepository>.value(
      value: security,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  SecurityQueryBloc(security)
                    ..add(const SecurityQueryEvent.load()),
            ),
            BlocProvider(create: (_) => SecurityMutationBloc(security)),
          ],
          child: const SecurityMutationSync(
            child: AppearanceSettingsPage(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

SecuritySettings _settings({String accent = 'emerald'}) => SecuritySettings(
  appLockEnabled: false,
  screenPrivacyEnabled: true,
  hideCodes: false,
  showNextCode: false,
  themeMode: 'system',
  accentColor: accent,
  deviceAccent: null,
  onboardingComplete: true,
  localeCode: 'en',
);

void main() {
  for (final width in [360.0, 800.0]) {
    testWidgets('theme and accent options stay on one page at width $width', (
      tester,
    ) async {
      final security = _MockSecurityRepository();
      var accent = 'emerald';
      when(security.loadSettings).thenAnswer(
        (_) async => _settings(accent: accent),
      );
      when(() => security.setAccentColor('mint')).thenAnswer((_) async {
        accent = 'mint';
      });
      when(() => security.setThemeMode(any())).thenAnswer((_) async {});

      await _pumpAppearance(tester, security, size: Size(width, 1600));

      expect(find.text('Appearance'), findsOneWidget);
      expect(find.text('App theme'), findsOneWidget);
      expect(find.text('Accent color'), findsOneWidget);

      // Theme is a vertical list of full-width rows.
      expect(find.byType(AppTile), findsNWidgets(3));
      expect(
        tester
            .widget<AppTile>(find.byKey(const ValueKey('theme-system')))
            .selected,
        isTrue,
      );
      await tester.tap(find.text('Dark'));
      await tester.pumpAndSettle();
      verify(() => security.setThemeMode('dark')).called(1);

      // Collapsed accent grid shows eight choices in two rows.
      expect(find.byKey(const ValueKey('accent-system')), findsOneWidget);
      expect(find.byKey(const ValueKey('accent-purple')), findsOneWidget);
      expect(find.byKey(const ValueKey('accent-magenta')), findsNothing);
      expect(find.text('Show more'), findsOneWidget);

      await tester.tap(find.text('Show more'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('accent-magenta')), findsOneWidget);
      expect(find.byKey(const ValueKey('accent-slate')), findsOneWidget);
      expect(find.text('Show less'), findsOneWidget);

      await tester.tap(find.text('Show less'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('accent-magenta')), findsNothing);
      expect(find.text('Show more'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('accent-mint')));
      await tester.pumpAndSettle();
      verify(() => security.setAccentColor('mint')).called(1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('collapsed accent grid keeps the selected accent visible', (
    tester,
  ) async {
    final security = _MockSecurityRepository();
    when(security.loadSettings).thenAnswer(
      (_) async => _settings(accent: 'slate'),
    );

    await _pumpAppearance(tester, security);

    expect(find.byKey(const ValueKey('accent-slate')), findsOneWidget);
    expect(find.byKey(const ValueKey('accent-magenta')), findsNothing);
  });
}
