import 'dart:async';

import 'package:authora/core/router/app_router.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/l10n/app_localizations_ne.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_segmented.dart';
import 'package:authora/ui/core/design/app_sheet.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_token_card.dart';
import 'package:authora/ui/features/security/views/security_gate.dart';
import 'package:authora/ui/features/security/views/vault_decrypting_screen.dart';
import 'package:authora/ui/features/security/views/vault_password_setup_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

/// The app's real setup routes and redirect, with a stand-in for Codes.
GoRouter _router(Widget Function(Widget child) gate) {
  final router = GoRouter(
    redirect: onboardingRedirect,
    routes: [
      ShellRoute(
        builder: (_, _, child) =>
            OnboardingRedirectListener(child: gate(child)),
        routes: [
          ...onboardingRoutes,
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: Text('Home')),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  return router;
}

Future<void> _pump(
  WidgetTester tester,
  _Repository repository, {
  Size size = const Size(390, 844),
  double scale = 1,
  String locale = 'en',
  bool dark = false,
  bool appLockEnabled = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  var onboardingComplete = false;
  when(repository.loadSettings).thenAnswer(
    (_) async => SecuritySettings(
      appLockEnabled: appLockEnabled,
      screenPrivacyEnabled: true,
      hideCodes: false,
      showNextCode: false,
      themeMode: dark ? 'dark' : 'light',
      accentColor: 'emerald',
      deviceAccent: null,
      onboardingComplete: onboardingComplete,
      localeCode: locale,
    ),
  );
  when(() => repository.setScreenPrivacyEnabled(any()))
      .thenAnswer((_) async {});
  when(repository.unlockAccounts).thenAnswer((_) async => true);
  when(() => repository.hasPasswordRequester).thenReturn(false);
  when(repository.isVaultReady).thenAnswer((_) async => true);
  when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
  when(repository.hasDeviceLock).thenAnswer((_) async => true);
  when(repository.setOnboardingComplete).thenAnswer((_) async {
    onboardingComplete = true;
  });
  final router = _router((child) => child);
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
          BlocProvider(
            create: (_) => AuthBloc(repository)..add(const AuthEvent.load()),
          ),
          BlocProvider(
            create: (context) => OnboardingBloc(
              initialSecurity: context.read<SecurityMutationBloc>().state,
            ),
          ),
        ],
        // Mirrors the root composition: a successful vault setup refreshes
        // the auth read model so the gate can leave onboarding.
        child: BlocListener<SecurityMutationBloc, SecurityMutationState>(
          listenWhen: (previous, current) =>
              previous.status != current.status ||
              previous.operation != current.operation,
          listener: (context, mutation) {
            if (mutation.status == SecurityMutationStatus.success &&
                mutation.operation == SecurityMutationOperation.vaultSetup) {
              context.read<AuthBloc>().add(const AuthEvent.refresh());
            }
          },
          child: MaterialApp.router(
            routerConfig: router,
            theme: dark ? AppTheme.dark() : AppTheme.light(),
            locale: Locale(locale),
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester, AppLocalizations l10n) async {
  await tester.tap(find.text(l10n.continueAction));
  await tester.pumpAndSettle();
}

/// Builds setup inside the security gate, as the app does, so the order in
/// which Back is handled is exercised.
Future<void> _pumpGates(
  WidgetTester tester,
  _Repository repository,
) async {
  when(repository.loadSettings).thenAnswer(
    (_) async => const SecuritySettings(
      appLockEnabled: false,
      screenPrivacyEnabled: true,
      hideCodes: false,
      showNextCode: false,
      themeMode: 'system',
      accentColor: 'emerald',
      deviceAccent: null,
      onboardingComplete: false,
    ),
  );
  when(() => repository.setScreenPrivacyEnabled(any()))
      .thenAnswer((_) async {});
  when(repository.unlockAccounts).thenAnswer((_) async => false);
  when(() => repository.hasPasswordRequester).thenReturn(false);
  when(repository.isVaultReady).thenAnswer((_) async => true);
  when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
  when(repository.hasDeviceLock).thenAnswer((_) async => true);
  when(repository.setOnboardingComplete).thenAnswer((_) async {});
  final tracker = NativeInteractionTracker();
  addTearDown(tracker.dispose);
  await tester.pumpWidget(
    RepositoryProvider<SecurityRepository>.value(
      value: repository,
      child: RepositoryProvider<NativeInteractionTracker>.value(
        value: tracker,
        child: MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  SecurityQueryBloc(repository)
                    ..add(const SecurityQueryEvent.load()),
            ),
            BlocProvider(create: (_) => SecurityMutationBloc(repository)),
            BlocProvider(
              create: (_) => AuthBloc(repository)..add(const AuthEvent.load()),
            ),
            BlocProvider(
              create: (context) => OnboardingBloc(
                initialSecurity: context.read<SecurityMutationBloc>().state,
              ),
            ),
          ],
          child: BlocListener<SecurityMutationBloc, SecurityMutationState>(
            listenWhen: (previous, current) =>
                previous.status != current.status ||
                previous.operation != current.operation,
            listener: (context, mutation) {
              if (mutation.status == SecurityMutationStatus.success &&
                  mutation.operation == SecurityMutationOperation.vaultSetup) {
                context.read<AuthBloc>().add(const AuthEvent.refresh());
              }
            },
            child: MaterialApp.router(
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router((child) => SecurityGate(child: child)),
            ),
          ),
        ),
      ),
    ),
  );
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
        if (configuration.locale == 'ne') {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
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
        expect(find.text(l10n.makeItYours), findsOneWidget);
        expect(find.byType(AppSegmented<String>), findsNWidgets(2));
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

  testWidgets('finish setup requires a confirmed strong vault password', (
    tester,
  ) async {
    final repository = _Repository();
    String? configured;
    final secured = Completer<void>();
    when(() => repository.setupVaultPassword(any())).thenAnswer((
      invocation,
    ) async {
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      configured = await request();
      if (configured != null) await secured.future;
      return configured != null;
    });
    await _pump(tester, repository);
    final l10n = AppLocalizationsEn();
    for (var i = 0; i < 2; i++) {
      await _next(tester, l10n);
    }
    await tester.tap(find.text(l10n.finishSetup));
    await tester.pumpAndSettle();
    expect(find.byType(VaultPasswordSetupScreen), findsOneWidget);
    expect(find.byType(AppSheet), findsNothing);
    expect(find.text(l10n.vaultPasswordTitle), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-input')),
      'weak',
    );
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-confirmation')),
      'weak',
    );
    await tester.tap(find.text(l10n.createPasswordAction));
    await tester.pump();
    verifyNever(repository.setOnboardingComplete);
    expect(find.text(l10n.passwordRequirementsNotMet), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-input')),
      'Vault123!',
    );
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-confirmation')),
      'Mismatch123!',
    );
    await tester.ensureVisible(find.text(l10n.createPasswordAction));
    await tester.tap(find.text(l10n.createPasswordAction));
    await tester.pump();
    expect(find.text(l10n.passwordMismatch), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-confirmation')),
      'Vault123!',
    );
    await tester.tap(find.text(l10n.createPasswordAction));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(l10n.securingVault), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(l10n.finishSetup), findsNothing);
    verifyNever(repository.setOnboardingComplete);
    secured.complete();
    await tester.pumpAndSettle();
    expect(configured, 'Vault123!');
    expect(find.text('Home'), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
    verify(repository.setOnboardingComplete).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancelling password setup leaves onboarding unfinished', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.setupVaultPassword(any())).thenAnswer((
      invocation,
    ) async {
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      return await request() != null;
    });
    await _pump(tester, repository);
    final l10n = AppLocalizationsEn();
    for (var i = 0; i < 2; i++) {
      await _next(tester, l10n);
    }
    await tester.tap(find.text(l10n.finishSetup));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.transferCancel));
    await tester.pumpAndSettle();
    verifyNever(repository.setOnboardingComplete);
    expect(find.text(l10n.finishSetup), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Android back goes to the previous setup step', (tester) async {
    final repository = _Repository();
    await _pump(tester, repository);
    final l10n = AppLocalizationsEn();
    await _next(tester, l10n);
    await _next(tester, l10n);
    expect(find.text(l10n.finishSetup), findsOneWidget);

    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text(l10n.makeItYours), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text(l10n.welcomeTitle), findsOneWidget);
    // The first step has nothing before it, so Back leaves the app.
    expect(await tester.binding.handlePopRoute(), isFalse);
  });

  testWidgets('Android back closes gate dialogs before the setup screen', (
    tester,
  ) async {
    final repository = _Repository();
    Future<bool> Function()? confirmPassword;
    when(() => repository.setPasswordConfirmation(any())).thenAnswer((
      invocation,
    ) {
      confirmPassword =
          invocation.positionalArguments.single as Future<bool> Function()?;
    });
    when(() => repository.verifyVaultPassword(any())).thenAnswer((_) async {});
    when(() => repository.setupVaultPassword(any())).thenAnswer((
      invocation,
    ) async {
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      return await request() != null;
    });
    await _pumpGates(tester, repository);
    final l10n = AppLocalizationsEn();
    for (var i = 0; i < 2; i++) {
      await _next(tester, l10n);
    }
    await tester.tap(find.text(l10n.finishSetup));
    await tester.pumpAndSettle();
    expect(find.byType(VaultPasswordSetupScreen), findsOneWidget);
    expect(
      find.byType(OnboardingScreen, skipOffstage: false),
      findsOneWidget,
    );

    // A gate-owned dialog now sits above the setup screen.
    final pending = confirmPassword!();
    await tester.pumpAndSettle();
    expect(find.byType(AppSheet), findsOneWidget);

    // SecurityGate registers first and consumes the first Back to close its
    // dialog, leaving the setup screen untouched.
    final first = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(first, isTrue);
    expect(find.byType(AppSheet), findsNothing);
    expect(find.byType(VaultPasswordSetupScreen), findsOneWidget);
    expect(await pending, isFalse);

    // The next Back reaches the router and pops the setup screen.
    final second = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(second, isTrue);
    expect(find.byType(VaultPasswordSetupScreen), findsNothing);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.text(l10n.finishSetup), findsOneWidget);
    // Still on the last step, not back at the start.
    expect(find.text(l10n.setProtection), findsOneWidget);
    verifyNever(repository.setOnboardingComplete);
    expect(tester.takeException(), isNull);
  });

  testWidgets('device security confirmation opens above the router Navigator', (
    tester,
  ) async {
    final repository = _Repository();
    when(repository.unlockAccounts).thenAnswer((_) async => true);
    when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
    await _pump(tester, repository, appLockEnabled: true);
    final l10n = AppLocalizationsEn();
    for (var i = 0; i < 2; i++) {
      await _next(tester, l10n);
    }
    await tester.tap(find.text(l10n.requireDeviceAuth));
    await tester.pumpAndSettle();
    expect(find.text(l10n.disableDeviceAuthTitle), findsOneWidget);
    await tester.tap(find.text(l10n.keepProtection));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);
    verifyNever(() => repository.setAppLockEnabled(false));
    expect(tester.takeException(), isNull);
  });

  testWidgets('appearance choices persist through existing security BLoC', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.setThemeMode('dark')).thenAnswer((_) async {});
    when(() => repository.setLocaleCode('ne')).thenAnswer((_) async {});
    await _pump(tester, repository, size: const Size(800, 1200));
    final l10n = AppLocalizationsEn();
    await _next(tester, l10n);
    await tester.tap(find.text(l10n.themeDark));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.languageNepali));
    await tester.tap(find.text(l10n.languageNepali));
    await tester.pumpAndSettle();
    verify(() => repository.setThemeMode('dark')).called(1);
    verify(() => repository.setLocaleCode('ne')).called(1);
  });

  testWidgets('finish is disabled while saving and failure can be retried', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.setupVaultPassword(any()))
        .thenAnswer((_) async => true);
    await _pump(tester, repository);
    var onboarded = false;
    when(repository.loadSettings).thenAnswer(
      (_) async => SecuritySettings(
        appLockEnabled: false,
        screenPrivacyEnabled: true,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'light',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: onboarded,
        localeCode: 'en',
      ),
    );
    final pending = Completer<void>();
    var attempts = 0;
    when(repository.setOnboardingComplete).thenAnswer((_) async {
      attempts++;
      if (attempts == 1) return pending.future;
      onboarded = true;
    });
    final l10n = AppLocalizationsEn();
    for (var i = 0; i < 2; i++) {
      await _next(tester, l10n);
    }
    await tester.tap(find.text(l10n.finishSetup));
    await tester.pump();
    // Provisioning runs as a securing screen; no button can be pressed again.
    expect(find.byType(VaultDecryptingScreen), findsOneWidget);
    expect(find.text(l10n.finishSetup), findsNothing);
    pending.completeError(StateError('failed'));
    await tester.pumpAndSettle();
    expect(find.byType(VaultDecryptingScreen), findsNothing);
    expect(find.text(l10n.msgSecurityUpdateFailed), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
    await tester.tap(find.text(l10n.finishSetup));
    await tester.pumpAndSettle();
    verify(repository.setOnboardingComplete).called(2);
    expect(find.byType(VaultDecryptingScreen), findsNothing);
    expect(find.text('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
