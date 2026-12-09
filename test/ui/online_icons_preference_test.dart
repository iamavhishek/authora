import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:authora/ui/features/settings/views/settings_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/security_mutation_sync.dart';

class _Repository extends Mock implements SecurityRepository {}

void main() {
  for (final onboarding in [true, false]) {
    testWidgets(
      '${onboarding ? 'onboarding' : 'settings'} toggles online icons and refreshes the saved preference',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final repository = _Repository();
        var saved = false;
        when(repository.loadSettings).thenAnswer(
          (_) async => SecuritySettings(
            appLockEnabled: false,
            screenPrivacyEnabled: false,
            hideCodes: false,
            showNextCode: false,
            themeMode: 'light',
            accentColor: 'emerald',
            deviceAccent: null,
            onboardingComplete: !onboarding,
            onlineIconsEnabled: saved,
          ),
        );
        when(() => repository.setScreenPrivacyEnabled(any()))
            .thenAnswer((_) async {});
        when(repository.loadDeferredSettings).thenAnswer(
          (_) async => SecurityDeferredSettings(
            hideCodes: false,
            showNextCode: false,
            copyWhenHiddenEnabled: false,
            tapToCopyEnabled: false,
            onlineIconsEnabled: saved,
            showAccountName: true,
            accountSort: 'oldest',
            gridViewEnabled: false,
          ),
        );
        when(() => repository.setOnlineIconsEnabled(any()))
            .thenAnswer((call) async {
              saved = call.positionalArguments.single as bool;
            });
        when(repository.hasDeviceLock).thenAnswer((_) async => true);
        final query = SecurityQueryBloc(repository)
          ..add(const SecurityQueryEvent.load());
        final mutation = SecurityMutationBloc(repository);
        addTearDown(query.close);
        addTearDown(mutation.close);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepositoryProvider<SecurityRepository>.value(
              value: repository,
              child: MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: query),
                  BlocProvider.value(value: mutation),
                  BlocProvider(
                    create: (_) => OnboardingBloc(),
                  ),
                ],
                child: SecurityMutationSync(
                  child: onboarding
                      ? const OnboardingScreen()
                      : const SettingsScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        if (onboarding) {
          for (var step = 0; step < 3; step++) {
            await tester.tap(find.byKey(const ValueKey('onboarding-next')));
            await tester.pumpAndSettle();
          }
        }
        final toggle = find.byKey(
          const ValueKey('online-service-icons-toggle'),
        );
        if (onboarding) {
          await tester.ensureVisible(toggle);
        } else {
          await tester.scrollUntilVisible(
            toggle,
            300,
            scrollable: find
                .descendant(
                  of: find.byType(ListView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
        }
        await tester.pumpAndSettle();
        final switchTile = find.descendant(
          of: toggle,
          matching: find.byType(Switch),
        );
        expect(tester.widget<Switch>(switchTile).value, isFalse);
        expect(find.textContaining('thesvg.org'), findsOneWidget);
        await tester.tap(switchTile);
        await tester.pumpAndSettle();
        expect(saved, isTrue);
        expect(query.state.onlineIconsEnabled, isTrue);
        expect(tester.widget<Switch>(switchTile).value, isTrue);
        await tester.tap(switchTile);
        await tester.pumpAndSettle();
        expect(saved, isFalse);
        expect(query.state.onlineIconsEnabled, isFalse);
        verify(() => repository.setOnlineIconsEnabled(true)).called(1);
        verify(() => repository.setOnlineIconsEnabled(false)).called(1);
        verifyNever(repository.authenticate);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('configured account icon reacts to the preference immediately', (
    tester,
  ) async {
    final repository = _Repository();
    var enabled = false;
    when(repository.loadSettings).thenAnswer(
      (_) async => SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: false,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'light',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
        onlineIconsEnabled: enabled,
      ),
    );
    when(() => repository.setScreenPrivacyEnabled(any()))
        .thenAnswer((_) async {});
    when(repository.loadDeferredSettings).thenAnswer(
      (_) async => SecurityDeferredSettings(
        hideCodes: false,
        showNextCode: false,
        copyWhenHiddenEnabled: false,
        tapToCopyEnabled: false,
        onlineIconsEnabled: enabled,
        showAccountName: true,
        accountSort: 'oldest',
        gridViewEnabled: false,
      ),
    );
    final query = SecurityQueryBloc(repository)
      ..add(const SecurityQueryEvent.load());
    addTearDown(query.close);
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: query,
          child: const ConfiguredAccountServiceIcon(issuer: 'GitHub'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FutureBuilder<String?>), findsNothing);
    enabled = true;
    query.add(const SecurityQueryEvent.refresh());
    await tester.pumpAndSettle();
    expect(find.byType(FutureBuilder<String?>), findsOneWidget);
    enabled = false;
    query.add(const SecurityQueryEvent.refresh());
    await tester.pumpAndSettle();
    expect(find.byType(FutureBuilder<String?>), findsNothing);
    expect(find.text('G'), findsOneWidget);
  });
}
