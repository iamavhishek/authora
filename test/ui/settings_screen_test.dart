import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/router/route_paths.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/features/settings/views/settings_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../support/security_mutation_sync.dart';

class _Repository extends Mock implements SecurityRepository {}

_Repository _repository({String localeCode = 'en'}) {
  final repository = _Repository();
  when(repository.loadSettings).thenAnswer(
    (_) async => SecuritySettings(
      appLockEnabled: false,
      screenPrivacyEnabled: false,
      hideCodes: false,
      showNextCode: false,
      themeMode: 'system',
      accentColor: 'emerald',
      deviceAccent: null,
      onboardingComplete: true,
      localeCode: localeCode,
    ),
  );
  when(repository.loadDeferredSettings).thenAnswer(
    (_) async => const SecurityDeferredSettings(
      hideCodes: false,
      showNextCode: false,
      tapToCopyEnabled: false,
      onlineIconsEnabled: false,
      showAccountName: true,
      accountSort: 'oldest',
      gridViewEnabled: false,
    ),
  );
  when(repository.hasDeviceLock).thenAnswer((_) async => true);
  when(() => repository.setScreenPrivacyEnabled(any()))
      .thenAnswer((_) async {});
  when(() => repository.setThemeMode(any())).thenAnswer((_) async {});
  when(() => repository.setLocaleCode(any())).thenAnswer((_) async {});
  return repository;
}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository, {
  Locale locale = const Locale('en'),
  Size size = const Size(800, 2400),
  double scale = 1,
  bool active = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    initialLocation: RoutePaths.settings,
    routes: [
      GoRoute(
        name: RouteNames.settings,
        path: RoutePaths.settings,
        builder: (_, _) =>
            TickerMode(enabled: active, child: const SettingsScreen()),
      ),
      GoRoute(
        name: RouteNames.tags,
        path: RoutePaths.tags,
        builder: (_, _) => Scaffold(appBar: AppBar(), body: const Text('T')),
      ),
      GoRoute(
        name: RouteNames.trash,
        path: RoutePaths.trash,
        builder: (_, _) => Scaffold(appBar: AppBar(), body: const Text('X')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    RepositoryProvider<SecurityRepository>.value(
      value: repository,
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                SecurityQueryBloc(repository)
                  ..add(const SecurityQueryEvent.load()),
          ),
          BlocProvider(create: (_) => SecurityMutationBloc(repository)),
        ],
        child: SecurityMutationSync(
          child: MaterialApp.router(
            theme: AppTheme.light(),
            locale: locale,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('every setting is on one page, protection first', (tester) async {
    await _pump(tester, _repository());
    var previous = double.negativeInfinity;
    for (final row in [
      'Security & privacy',
      'App lock',
      'Screen privacy',
      'Hide verification codes',
      'Online service icons',
      'Codes',
      'Tap to copy',
      'Show next code',
      'Show account name',
      'Accounts',
      'Manage tags',
      'Trash',
      'General',
      'App theme',
      'App language',
      'About',
      'Local encrypted storage',
      'Brand icons',
    ]) {
      expect(find.text(row), findsOneWidget, reason: row);
      final top = tester.getTopLeft(find.text(row)).dy;
      expect(top, greaterThan(previous), reason: row);
      previous = top;
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('tags and trash open as pages with a way back', (tester) async {
    await _pump(tester, _repository());
    for (final (row, marker) in [('Manage tags', 'T'), ('Trash', 'X')]) {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      expect(find.text(marker), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
    }
  });

  testWidgets('theme and language are chosen from a sheet', (tester) async {
    final repository = _repository();
    await _pump(tester, repository);
    expect(find.text('Dark'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('theme-setting')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    verify(() => repository.setThemeMode('dark')).called(1);

    await tester.tap(find.byKey(const ValueKey('language-setting')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nepali'));
    await tester.pumpAndSettle();
    verify(() => repository.setLocaleCode('ne')).called(1);
  });

  testWidgets('Nepali fits a small phone with large text', (tester) async {
    await _pump(
      tester,
      _repository(localeCode: 'ne'),
      locale: const Locale('ne'),
      size: const Size(360, 640),
      scale: 1.5,
    );
    expect(find.text('सेटिङ'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('एपको भाषा'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed load offers a retry', (tester) async {
    final repository = _repository();
    when(repository.loadSettings).thenThrow(StateError('broken'));
    await _pump(tester, repository);
    clearInteractions(repository);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    verify(repository.loadSettings).called(1);
  });

  for (final active in [true, false]) {
    testWidgets('save errors show only while the tab is open ($active)', (
      tester,
    ) async {
      final repository = _repository();
      when(() => repository.setThemeMode(any())).thenThrow(StateError('no'));
      await _pump(tester, repository, active: active);
      tester
          .element(find.byType(SettingsScreen))
          .read<SecurityMutationBloc>()
          .add(const SecurityMutationEvent.setThemeMode('dark'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.byType(SnackBar),
        active ? findsOneWidget : findsNothing,
      );
    });
  }
}
