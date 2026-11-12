import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/ui/features/security/views/security_gate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

void main() {
  testWidgets('native prompt hides the app without disposing its form', (
    tester,
  ) async {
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
        onboardingComplete: false,
      ),
    );
    final tracker = NativeInteractionTracker();
    final bloc = AuthBloc(repository)..add(const AuthEvent.load());
    addTearDown(tracker.dispose);
    addTearDown(bloc.close);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: tracker,
        child: BlocProvider.value(
          value: bloc,
          child: const MaterialApp(
            home: SecurityGate(child: Scaffold(body: TextField())),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'setup in progress');
    final form = tester.element(find.byType(TextField));
    bloc.suspendForNativeInteraction();
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(
      tester.element(find.byType(TextField, skipOffstage: false)),
      same(form),
    );
    bloc.add(const AuthEvent.resume());
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(TextField)), same(form));
    expect(find.text('setup in progress'), findsOneWidget);
    verifyNever(repository.unlockAccounts);
    verifyNever(repository.clearVaultKey);
  });

  testWidgets(
    'canceling biometrics exposes PIN fallback without retrying biometrics',
    (tester) async {
      final repository = _Repository();
      when(repository.loadSettings).thenAnswer(
        (_) async => const SecuritySettings(
          appLockEnabled: true,
          biometricUnlockEnabled: true,
          appPinEnabled: true,
          screenPrivacyEnabled: false,
          hideCodes: false,
          showNextCode: false,
          themeMode: 'system',
          accentColor: 'emerald',
          deviceAccent: null,
          onboardingComplete: true,
        ),
      );
      when(() => repository.setScreenPrivacyEnabled(false))
          .thenAnswer((_) async {});
      when(repository.unlockAccounts).thenAnswer((_) async => false);
      when(() => repository.unlockAccounts(usePin: true))
          .thenAnswer((_) async => true);
      when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
      final tracker = NativeInteractionTracker();
      final bloc = AuthBloc(repository)..add(const AuthEvent.load());
      addTearDown(tracker.dispose);
      addTearDown(bloc.close);
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<NativeInteractionTracker>.value(value: tracker),
            RepositoryProvider<SecurityRepository>.value(value: repository),
          ],
          child: BlocProvider.value(
            value: bloc,
            child: const MaterialApp(
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: SecurityGate(child: Text('Unlocked home')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Unlocked home'), findsNothing);
      expect(find.text(AppLocalizationsEn().usePin), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('vault-use-pin')));
      await tester.pumpAndSettle();
      expect(find.text('Unlocked home'), findsOneWidget);
      verify(repository.unlockAccounts).called(1);
      verify(() => repository.unlockAccounts(usePin: true)).called(1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('password recovery survives replacement of the locked screen', (
    tester,
  ) async {
    final repository = _Repository();
    String? entered;
    VoidCallback? vaultStarted;
    when(() => repository.setVaultUnlockStarted(any()))
        .thenAnswer((invocation) {
          vaultStarted = invocation.positionalArguments.single as VoidCallback?;
        });
    when(repository.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: false,
        vaultPasswordEnabled: true,
        screenPrivacyEnabled: false,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    );
    when(() => repository.setScreenPrivacyEnabled(false))
        .thenAnswer((_) async {});
    when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
    when(() => repository.unlockWithPassword(any())).thenAnswer((
      invocation,
    ) async {
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      vaultStarted?.call();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      entered = await request();
      return entered == 'Vault123!';
    });
    final tracker = NativeInteractionTracker();
    addTearDown(tracker.dispose);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Column(
              children: [
                const Text('Unlocked home'),
                TextButton(
                  onPressed: () => showDialog<void>(
                    context: context,
                    useRootNavigator: false,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Account dialog'),
                      actions: [
                        TextButton(
                          onPressed: () => dialogContext.pop(),
                          child: const Text('Close account dialog'),
                        ),
                      ],
                    ),
                  ),
                  child: const Text('Open account dialog'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepositoryProvider.value(
        value: tracker,
        child: BlocProvider(
          create: (_) => AuthBloc(repository)..add(const AuthEvent.load()),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => SecurityGate(child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizationsEn();
    await tester.tap(find.text(l10n.unlock));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-input')),
      'Vault123!',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(entered, 'Vault123!');
    expect(find.text('Unlocked home'), findsOneWidget);
    await tester.tap(find.text('Open account dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Account dialog'), findsOneWidget);
    await tester.tap(find.text('Close account dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Account dialog'), findsNothing);
    expect(find.text('Unlocked home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
