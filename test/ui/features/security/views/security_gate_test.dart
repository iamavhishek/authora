import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/l10n/app_localizations_en.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/ui/features/security/views/security_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

void main() {
  testWidgets('locked router app can open its password dialog and unlock', (
    tester,
  ) async {
    final repository = _Repository();
    String? entered;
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
          create: (_) =>
              SecurityQueryBloc(repository)
                ..add(const SecurityQueryEvent.load()),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (_, child) => SecurityGate(child: child!),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizationsEn();
    await tester.tap(find.text(l10n.unlock));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Vault123!');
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
