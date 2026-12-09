import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/language_settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/security_mutation_sync.dart';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

Future<void> _pumpLanguage(
  WidgetTester tester,
  _MockSecurityRepository security, {
  Locale locale = const Locale('ne'),
  Size size = const Size(800, 2400),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  when(security.hasDeviceLock).thenAnswer((_) async => true);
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
            child: LanguageSettingsPage(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('language page renders Nepali strings with Nepali locale', (
    tester,
  ) async {
    final security = _MockSecurityRepository();
    when(security.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: true,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
        localeCode: 'ne',
      ),
    );
    when(
      () => security.setScreenPrivacyEnabled(any()),
    ).thenAnswer((_) async {});

    await _pumpLanguage(tester, security);

    expect(find.text('भाषा'), findsOneWidget);
    expect(find.text('एपको भाषा'), findsOneWidget);
    expect(find.text('भेरिफिकेसन कोड'), findsNothing);
    expect(find.byType(Wrap), findsNothing);
    expect(find.byType(AppTile), findsNWidgets(3));
    expect(
      tester
          .widget<AppTile>(find.byKey(const ValueKey('language-ne')))
          .selected,
      isTrue,
    );
  });

  testWidgets('language page renders English strings with English locale', (
    tester,
  ) async {
    final security = _MockSecurityRepository();
    when(security.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: true,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
        localeCode: 'en',
      ),
    );
    when(
      () => security.setScreenPrivacyEnabled(any()),
    ).thenAnswer((_) async {});

    await _pumpLanguage(tester, security, locale: const Locale('en'));

    expect(find.text('Language'), findsOneWidget);
    expect(find.text('App language'), findsOneWidget);
    expect(find.text('सेटिङ'), findsNothing);
  });

  testWidgets('choosing Nepali persists the locale selection', (tester) async {
    final security = _MockSecurityRepository();
    when(security.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: true,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    );
    when(
      () => security.setScreenPrivacyEnabled(any()),
    ).thenAnswer((_) async {});
    when(
      () => security.setLocaleCode(any()),
    ).thenAnswer((_) async {});

    await _pumpLanguage(tester, security, locale: const Locale('en'));

    await tester.tap(find.text('Nepali'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    verify(() => security.setLocaleCode('ne')).called(1);
  });
}
