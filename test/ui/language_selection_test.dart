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
  Size size = const Size(800, 2400),
}) async {
  tester.view.physicalSize = size;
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
  for (final width in [360.0, 800.0]) {
    testWidgets('accent row scrolls and Show all adapts at width $width', (
      tester,
    ) async {
      final security = _MockSecurityRepository();
      var accent = 'emerald';
      when(security.loadSettings).thenAnswer(
        (_) async => SecuritySettings(
          appLockEnabled: false,
          screenPrivacyEnabled: true,
          hideCodes: false,
          showNextCode: false,
          themeMode: 'light',
          accentColor: accent,
          deviceAccent: null,
          onboardingComplete: true,
          localeCode: 'en',
        ),
      );
      when(() => security.setScreenPrivacyEnabled(any()))
          .thenAnswer((_) async {});
      when(() => security.setAccentColor('mint')).thenAnswer((_) async {
        accent = 'mint';
      });
      await _pumpSettings(
        tester,
        security,
        locale: const Locale('en'),
        size: Size(width, 800),
      );
      final row = find.byKey(const ValueKey('accent-color-row'));
      expect(
        tester
            .widget<ListView>(
              find.descendant(of: row, matching: find.byType(ListView)),
            )
            .scrollDirection,
        Axis.horizontal,
      );
      await tester.drag(row, const Offset(-2400, 0));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.text('Slate')).overlaps(tester.getRect(row)),
        isTrue,
      );
      await tester.tap(find.text('Show all'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), width >= 600 ? findsOneWidget : findsNothing);
      expect(
        find.byType(BottomSheet),
        width < 600 ? findsOneWidget : findsNothing,
      );
      expect(find.text('Slate'), findsNWidgets(2));
      await tester.tap(find.text('Mint').last);
      await tester.pumpAndSettle();
      verify(() => security.setAccentColor('mint')).called(1);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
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

    expect(find.text('सेटिङ'), findsOneWidget);
    expect(find.text('एपको भाषा'), findsOneWidget);
    expect(find.text('भेरिफिकेसन कोड'), findsNothing);
    expect(find.text('बायोमेट्रिक्स'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('language-ne')))
          .selected,
      isTrue,
    );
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

    await _pumpSettings(tester, security, locale: const Locale('en'));

    await tester.tap(find.text('Nepali'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    verify(() => security.setLocaleCode('ne')).called(1);
  });
}
