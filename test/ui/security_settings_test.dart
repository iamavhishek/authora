import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/l10n/app_localizations_ne.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/security/views/app_pin_screen.dart';
import 'package:authora/ui/features/settings/views/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

void main() {
  test('lock explanation and PIN switch text exist in both languages', () {
    final en = AppLocalizationsEn();
    final ne = AppLocalizationsNe();
    expect(
      en.appLockExplanation,
      'App lock is on when your screen lock or biometrics, or an app PIN, is enabled.',
    );
    expect(ne.appLockExplanation, isNotEmpty);
    expect(ne.appLockExplanation, isNot(en.appLockExplanation));
    expect(en.removePinSwitchToScreenLockMessage, isNotEmpty);
    expect(ne.removePinSwitchToScreenLockMessage, isNotEmpty);
    expect(
      ne.removePinSwitchToScreenLockMessage,
      isNot(en.removePinSwitchToScreenLockMessage),
    );
  });

  testWidgets('security has two rows and PIN actions live on the next page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _Repository();
    when(() => repository.setScreenPrivacyEnabled(any()))
        .thenAnswer((_) async {});
    var biometric = true;
    var pin = true;
    when(repository.hasAppPin).thenAnswer((_) async => pin);
    when(repository.hasDeviceLock).thenAnswer((_) async => true);
    when(repository.authenticate).thenAnswer((_) async => true);
    when(repository.removeAppPin).thenAnswer((_) async {
      pin = false;
    });
    when(repository.loadSettings).thenAnswer(
      (_) async => SecuritySettings(
        appLockEnabled: true,
        appPinEnabled: pin,
        biometricUnlockEnabled: biometric,
        screenPrivacyEnabled: false,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    );
    when(repository.disableBiometrics).thenAnswer((_) async {
      biometric = false;
      return true;
    });
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
        GoRoute(
          name: 'appPin',
          path: '/settings/pin',
          builder: (_, _) => const AppPinScreen(),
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
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizationsEn();
    final toggle = find.byKey(const ValueKey('biometric-setting'));
    await tester.ensureVisible(toggle);
    expect(tester.widget(toggle), isA<AppTile>());
    expect(find.text(l10n.pinChangeTitle), findsNothing);
    expect(find.text(l10n.pinRemoveTitle), findsNothing);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    verify(repository.disableBiometrics).called(1);
    expect(tester.widget<AppTile>(toggle).value, isFalse);
    final pinRow = find.byKey(const ValueKey('app-pin-setting'));
    expect(
      find.descendant(of: pinRow, matching: find.byType(VerticalDivider)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: pinRow, matching: find.byType(Switch)),
      findsOneWidget,
    );
    await tester.tap(find.text(l10n.appPinTitle));
    await tester.pumpAndSettle();
    expect(find.byType(AppPinScreen), findsOneWidget);
    expect(find.text(l10n.pinChangeTitle), findsOneWidget);
    expect(find.text(l10n.pinRemoveTitle), findsOneWidget);
    expect(find.byKey(const ValueKey('biometric-setting')), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tester.tap(
      find.descendant(of: pinRow, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    // Biometrics are off but the phone has a screen lock, so removing the
    // PIN explains that app lock switches to the screen lock.
    expect(find.text(l10n.removePinSwitchToScreenLockMessage), findsOneWidget);
    await tester.tap(find.text(l10n.remove));
    await tester.pumpAndSettle();
    verify(repository.authenticate).called(1);
    verify(repository.removeAppPin).called(1);
    expect(find.byType(AppPinScreen), findsNothing);
    expect(
      tester
          .widget<Switch>(
            find.descendant(of: pinRow, matching: find.byType(Switch)),
          )
          .value,
      isFalse,
    );
  });

  testWidgets('a failed PIN change refreshes the security state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    final repository = _Repository();
    when(() => repository.setScreenPrivacyEnabled(any()))
        .thenAnswer((_) async {});
    when(repository.hasAppPin).thenAnswer((_) async => true);
    when(repository.hasDeviceLock).thenAnswer((_) async => true);
    when(repository.authenticate).thenAnswer((_) async => true);
    when(repository.removeAppPin).thenThrow(StateError('Cancelled'));
    when(repository.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: true,
        appPinEnabled: true,
        biometricUnlockEnabled: true,
        screenPrivacyEnabled: false,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    );
    final router = GoRouter(
      initialLocation: '/settings',
      routes: [
        GoRoute(
          path: '/settings',
          builder: (_, _) => const SettingsScreen(),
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
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('app-lock-explanation')), findsOneWidget);
    final pinRow = find.byKey(const ValueKey('app-pin-setting'));
    await tester.ensureVisible(pinRow);
    await tester.tap(
      find.descendant(of: pinRow, matching: find.byType(Switch)),
    );
    await tester.pumpAndSettle();
    verify(repository.removeAppPin).called(1);
    expect(find.text(AppLocalizationsEn().pinUnavailable), findsOneWidget);
    verify(repository.loadSettings).called(2);
  });
}
