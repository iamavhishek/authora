import 'package:auth_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:auth_app/presentation/auth/bloc/auth_event.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/ui/core/account_service_icon.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:auth_app/ui/features/settings/views/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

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
        when(() => repository.setOnlineIconsEnabled(any()))
            .thenAnswer((call) async {
              saved = call.positionalArguments.single as bool;
            });
        final query = SecurityQueryBloc(repository)
          ..add(const SecurityQueryEvent.load());
        final mutation = SecurityMutationBloc(repository);
        final auth = AuthBloc(repository)..add(const AuthEvent.load());
        addTearDown(auth.close);
        addTearDown(query.close);
        addTearDown(mutation.close);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: auth),
                BlocProvider.value(value: query),
                BlocProvider.value(value: mutation),
              ],
              child: onboarding
                  ? const OnboardingScreen()
                  : const SettingsScreen(),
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
          matching: find.byType(SwitchListTile),
        );
        expect(tester.widget<SwitchListTile>(switchTile).value, isFalse);
        expect(find.textContaining('thesvg.org'), findsOneWidget);
        await tester.tap(switchTile);
        await tester.pumpAndSettle();
        expect(saved, isTrue);
        expect(query.state.onlineIconsEnabled, isTrue);
        expect(tester.widget<SwitchListTile>(switchTile).value, isTrue);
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
