import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/router/route_paths.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/features/settings/views/about_settings_page.dart';
import 'package:authora/ui/features/settings/views/appearance_settings_page.dart';
import 'package:authora/ui/features/settings/views/codes_display_settings_page.dart';
import 'package:authora/ui/features/settings/views/data_settings_page.dart';
import 'package:authora/ui/features/settings/views/language_settings_page.dart';
import 'package:authora/ui/features/settings/views/privacy_settings_page.dart';
import 'package:authora/ui/features/settings/views/security_settings_page.dart';
import 'package:authora/ui/features/settings/views/settings_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

GoRouter _router() => GoRouter(
  initialLocation: RoutePaths.settings,
  routes: [
    GoRoute(
      name: RouteNames.settings,
      path: RoutePaths.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      name: RouteNames.securitySettings,
      path: RoutePaths.securitySettings,
      builder: (context, state) => const SecuritySettingsPage(),
    ),
    GoRoute(
      name: RouteNames.privacySettings,
      path: RoutePaths.privacySettings,
      builder: (context, state) => const PrivacySettingsPage(),
    ),
    GoRoute(
      name: RouteNames.codesDisplaySettings,
      path: RoutePaths.codesDisplaySettings,
      builder: (context, state) => const CodesDisplaySettingsPage(),
    ),
    GoRoute(
      name: RouteNames.appearanceSettings,
      path: RoutePaths.appearanceSettings,
      builder: (context, state) => const AppearanceSettingsPage(),
    ),
    GoRoute(
      name: RouteNames.languageSettings,
      path: RoutePaths.languageSettings,
      builder: (context, state) => const LanguageSettingsPage(),
    ),
    GoRoute(
      name: RouteNames.dataSettings,
      path: RoutePaths.dataSettings,
      builder: (context, state) => const DataSettingsPage(),
    ),
    GoRoute(
      name: RouteNames.aboutSettings,
      path: RoutePaths.aboutSettings,
      builder: (context, state) => const AboutSettingsPage(),
    ),
  ],
);

void main() {
  testWidgets('settings hub keeps each section on its own page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _Repository();
    when(repository.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: false,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
        localeCode: 'en',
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
    final query = SecurityQueryBloc(repository)
      ..add(const SecurityQueryEvent.load());
    final mutation = SecurityMutationBloc(repository);
    final router = _router();
    addTearDown(query.close);
    addTearDown(mutation.close);
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepositoryProvider<SecurityRepository>.value(
        value: repository,
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: query),
            BlocProvider.value(value: mutation),
          ],
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final (row, marker) in [
      ('Security', 'Screen lock or biometrics'),
      ('Privacy', 'Online service icons'),
      ('Codes & display', 'Hide verification codes'),
      ('Appearance', 'App theme'),
      ('Language', 'App language'),
      ('Data', 'Manage tags'),
      ('About', 'Local encrypted storage'),
    ]) {
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      expect(find.text(marker), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
    }

    expect(tester.takeException(), isNull);
  });
}
