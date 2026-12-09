import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/security_settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/security_mutation_sync.dart';

class _Repository extends Mock implements SecurityRepository {}

Future<void> _pumpSecurityPage(
  WidgetTester tester,
  _Repository repository, {
  bool hasDeviceLock = true,
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  when(repository.hasDeviceLock).thenAnswer((_) async => hasDeviceLock);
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
        child: const SecurityMutationSync(
          child: MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SecuritySettingsPage(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('security copy no longer mentions an app PIN', () {
    final en = AppLocalizationsEn();
    expect(en.biometricsTitle, 'Screen lock or biometrics');
    expect(en.biometricsSettingHint, isNotEmpty);
  });

  testWidgets('security shows the screen-lock toggle and no app PIN row', (
    tester,
  ) async {
    final repository = _Repository();
    var biometric = false;
    when(() => repository.setScreenPrivacyEnabled(any()))
        .thenAnswer((_) async {});
    when(repository.loadSettings).thenAnswer(
      (_) async => SecuritySettings(
        appLockEnabled: biometric,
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
    when(repository.switchToBiometrics).thenAnswer((_) async {
      biometric = true;
      return true;
    });
    when(repository.disableBiometrics).thenAnswer((_) async {
      biometric = false;
      return true;
    });

    await _pumpSecurityPage(tester, repository);

    expect(find.text('Security'), findsOneWidget);
    final toggle = find.byKey(const ValueKey('biometric-setting'));
    await tester.ensureVisible(toggle);
    expect(toggle, findsOneWidget);
    expect(find.byKey(const ValueKey('app-pin-setting')), findsNothing);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    verify(repository.switchToBiometrics).called(1);
    expect(tester.widget<AppTile>(toggle).value, isTrue);

    await tester.tap(toggle);
    await tester.pumpAndSettle();
    verify(repository.disableBiometrics).called(1);
    expect(tester.widget<AppTile>(toggle).value, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'explains the vault-password fallback without a screen lock',
    (tester) async {
      final repository = _Repository();
      when(repository.loadSettings).thenAnswer(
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

      await _pumpSecurityPage(tester, repository, hasDeviceLock: false);

      expect(
        find.text(AppLocalizationsEn().deviceAuthPasswordNotice),
        findsOneWidget,
      );
    },
  );
}
