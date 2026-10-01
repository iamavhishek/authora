import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/ui/features/settings/views/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSecurityRepository extends Mock implements SecurityRepository {}

Future<void> _pumpSettings(
  WidgetTester tester,
  _MockSecurityRepository security, {
  Locale locale = const Locale('ne'),
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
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
        child: const SettingsScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('settings renders Nepali strings with Nepali locale', (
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

    await _pumpSettings(tester, security);

    expect(find.text('सेटिङहरू'), findsOneWidget);
    expect(find.text('एप भाषा'), findsOneWidget);
    expect(find.text('प्रमाणीकरण कोडहरू'), findsNothing);
    expect(find.text('उपकरण प्रमाणीकरण आवश्यक'), findsOneWidget);
    expect(find.text('ट्र्यास'), findsOneWidget);
  });

  testWidgets('settings renders English strings with English locale', (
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

    await _pumpSettings(tester, security, locale: const Locale('en'));

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('App language'), findsOneWidget);
    expect(find.text('सेटिङहरू'), findsNothing);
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

    await _pumpSettings(tester, security, locale: const Locale('en'));

    await tester.tap(find.text('Nepali'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    verify(() => security.setLocaleCode('ne')).called(1);
  });
}
