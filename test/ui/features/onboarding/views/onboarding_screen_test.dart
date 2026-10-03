import 'dart:async';

import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/l10n/app_localizations_en.dart';
import 'package:auth_app/l10n/app_localizations_ne.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_token_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository, {
  Size size = const Size(390, 844),
  double scale = 1,
  String locale = 'en',
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  when(repository.loadSettings).thenAnswer(
    (_) async => SecuritySettings(
      appLockEnabled: false,
      screenPrivacyEnabled: true,
      hideCodes: false,
      showNextCode: false,
      themeMode: dark ? 'dark' : 'light',
      accentColor: 'emerald',
      deviceAccent: null,
      onboardingComplete: false,
      localeCode: locale,
    ),
  );
  when(() => repository.setScreenPrivacyEnabled(any()))
      .thenAnswer((_) async {});
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark('emerald') : AppTheme.light('emerald'),
      locale: Locale(locale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                SecurityQueryBloc(repository)
                  ..add(const SecurityQueryEvent.load()),
          ),
          BlocProvider(create: (_) => SecurityMutationBloc(repository)),
        ],
        child: const OnboardingScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester, AppLocalizations l10n) async {
  await tester.tap(find.text(l10n.continueAction));
  await tester.pumpAndSettle();
}

void main() {
  for (final configuration in [
    (size: const Size(360, 640), scale: 1.0, locale: 'en', dark: false),
    (size: const Size(360, 640), scale: 1.5, locale: 'ne', dark: true),
    (size: const Size(800, 900), scale: 1.0, locale: 'en', dark: false),
    (size: const Size(1280, 800), scale: 1.0, locale: 'en', dark: true),
  ]) {
    testWidgets(
      'all onboarding steps fit ${configuration.size} ${configuration.locale} at ${configuration.scale}x',
      (tester) async {
        final repository = _Repository();
        await _pump(
          tester,
          repository,
          size: configuration.size,
          scale: configuration.scale,
          locale: configuration.locale,
          dark: configuration.dark,
        );
        final l10n = configuration.locale == 'ne'
            ? AppLocalizationsNe()
            : AppLocalizationsEn();
        expect(find.text(l10n.welcomeTitle), findsOneWidget);
        expect(find.byType(OnboardingTokenCard), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _next(tester, l10n);
        expect(find.text(l10n.privateByDesign), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _next(tester, l10n);
        expect(find.text(l10n.makeItYours), findsOneWidget);
        expect(find.byType(SegmentedButton<String>), findsNothing);
        expect(tester.takeException(), isNull);
        await _next(tester, l10n);
        expect(find.text(l10n.setProtection), findsOneWidget);
        expect(find.text(l10n.finishSetup), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(l10n.back));
        await tester.pumpAndSettle();
        expect(find.text(l10n.makeItYours), findsOneWidget);
      },
    );
  }

  testWidgets('appearance choices persist through existing security BLoC', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.setThemeMode('dark')).thenAnswer((_) async {});
    when(() => repository.setAccentColor('mint')).thenAnswer((_) async {});
    when(() => repository.setLocaleCode('ne')).thenAnswer((_) async {});
    await _pump(tester, repository, size: const Size(800, 1200));
    final l10n = AppLocalizationsEn();
    await _next(tester, l10n);
    await _next(tester, l10n);
    await tester.tap(find.text(l10n.themeDark));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('onboarding-accent-mint')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.languageNepali));
    await tester.tap(find.text(l10n.languageNepali));
    await tester.pumpAndSettle();
    verify(() => repository.setThemeMode('dark')).called(1);
    verify(() => repository.setAccentColor('mint')).called(1);
    verify(() => repository.setLocaleCode('ne')).called(1);
  });

  testWidgets('finish is disabled while saving and failure can be retried', (
    tester,
  ) async {
    final repository = _Repository();
    final pending = Completer<void>();
    when(repository.setOnboardingComplete).thenAnswer((_) => pending.future);
    await _pump(tester, repository);
    final l10n = AppLocalizationsEn();
    for (var i = 0; i < 3; i++) {
      await _next(tester, l10n);
    }
    await tester.tap(find.text(l10n.finishSetup));
    await tester.pump();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    pending.completeError(StateError('failed'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    when(repository.setOnboardingComplete).thenAnswer((_) async {});
    await tester.tap(find.text(l10n.finishSetup));
    await tester.pumpAndSettle();
    verify(repository.setOnboardingComplete).called(2);
    expect(tester.takeException(), isNull);
  });
}
