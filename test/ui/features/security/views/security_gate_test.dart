import 'dart:async';

import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/l10n/app_localizations_en.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/ui/features/security/views/security_gate.dart';
import 'package:authora/ui/features/security/views/vault_decrypting_screen.dart';
import 'package:authora/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements SecurityRepository {}

class _FakeTimer implements Timer {
  _FakeTimer(this.callback);
  final void Function() callback;
  bool _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    callback();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

class _FakeClock {
  DateTime wall = DateTime(2026, 1, 1, 12);
  Duration mono = Duration.zero;
  final List<_FakeTimer> timers = [];

  Timer create(Duration duration, void Function() callback) {
    final timer = _FakeTimer(callback);
    timers.add(timer);
    return timer;
  }

  void advance(Duration duration) {
    wall = wall.add(duration);
    mono += duration;
  }
}

class _GateCallbacks {
  Future<bool> Function()? confirmation;
}

/// Mirrors the production prompt registration: SecurityGate registers a vault
/// password requester on the repository, and AuthBloc asks for it by getter.
void _stubPasswordPrompt(_Repository repository) {
  Future<String?> Function()? requester;
  when(() => repository.setPasswordRequester(any())).thenAnswer((invocation) {
    requester =
        invocation.positionalArguments.single as Future<String?> Function()?;
  });
  when(() => repository.hasPasswordRequester).thenReturn(true);
  when(repository.requestVaultPassword).thenAnswer(
    (_) => requester?.call() ?? Future<String?>.value(),
  );
}

/// The gate where the app has it: the shell around every page of the router.
GoRouter _gateShell(List<RouteBase> routes) {
  final router = GoRouter(
    routes: [
      ShellRoute(
        builder: (_, _, child) => SecurityGate(child: child),
        routes: routes,
      ),
    ],
  );
  addTearDown(router.dispose);
  return router;
}

GoRouter _gateRouter(Widget page) =>
    _gateShell([GoRoute(path: '/', builder: (_, _) => page)]);

const _gateUnlocked = SecuritySettings(
  appLockEnabled: false,
  screenPrivacyEnabled: false,
  hideCodes: false,
  showNextCode: false,
  themeMode: 'system',
  accentColor: 'emerald',
  deviceAccent: null,
  onboardingComplete: true,
);

Future<
  ({
    _GateCallbacks callbacks,
    NativeInteractionTracker tracker,
    AuthBloc bloc,
  })
>
_pumpGate(
  WidgetTester tester,
  _Repository repository, {
  required SecuritySettings settings,
  Widget child = const Text('Unlocked home'),
  AuthBloc? bloc,
  Future<bool> Function()? unlockAccounts,
  bool hasDeviceLock = true,
}) async {
  final callbacks = _GateCallbacks();
  _stubPasswordPrompt(repository);
  when(repository.loadSettings).thenAnswer((_) async => settings);
  when(repository.hasDeviceLock).thenAnswer((_) async => hasDeviceLock);
  when(() => repository.setPasswordConfirmation(any())).thenAnswer((
    invocation,
  ) {
    callbacks.confirmation =
        invocation.positionalArguments.single as Future<bool> Function()?;
  });
  when(() => repository.setScreenPrivacyEnabled(any()))
      .thenAnswer((_) async {});
  when(
    repository.unlockAccounts,
  ).thenAnswer((_) => unlockAccounts?.call() ?? Future.value(false));
  when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
  final tracker = NativeInteractionTracker();
  final auth = bloc ?? AuthBloc(repository);
  addTearDown(tracker.dispose);
  addTearDown(auth.close);
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<NativeInteractionTracker>.value(value: tracker),
        RepositoryProvider<SecurityRepository>.value(value: repository),
      ],
      child: BlocProvider.value(
        value: auth,
        child: MaterialApp.router(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: _gateRouter(child),
        ),
      ),
    ),
  );
  // Load only after the gate has registered its password requester, mirroring
  // the real (asynchronous) settings load.
  await tester.pumpAndSettle();
  auth.add(const AuthEvent.load());
  await tester.pumpAndSettle();
  return (callbacks: callbacks, tracker: tracker, bloc: auth);
}

/// A full background transition. `paused` disables frame production, so callers
/// must return to `inactive` before expecting repaints.
void _background(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
}

/// Returns to `inactive` (not `resumed`) so frames are produced without
/// triggering the resume auto-unlock.
void _showAgain(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
}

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
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: tracker),
          RepositoryProvider<SecurityRepository>.value(value: repository),
        ],
        child: BlocProvider.value(
          value: bloc,
          child: MaterialApp.router(
            routerConfig: _gateRouter(const Scaffold(body: TextField())),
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
    'a short background covers the form and keeps its entered text',
    (tester) async {
      final repository = _Repository();
      final clock = _FakeClock();
      final bloc = AuthBloc(
        repository,
        now: () => clock.wall,
        monotonic: () => clock.mono,
        timerFactory: clock.create,
      );
      await _pumpGate(
        tester,
        repository,
        settings: const SecuritySettings(
          appLockEnabled: true,
          screenPrivacyEnabled: false,
          hideCodes: false,
          showNextCode: false,
          themeMode: 'system',
          accentColor: 'emerald',
          deviceAccent: null,
          onboardingComplete: true,
        ),
        child: const Scaffold(body: TextField()),
        unlockAccounts: () async => true,
        bloc: bloc,
      );
      expect(bloc.state.secretsAccessible, isTrue);
      await tester.enterText(find.byType(TextField), 'setup in progress');
      final form = tester.element(find.byType(TextField));

      _background(tester);
      await tester.pump();
      expect(bloc.state.covered, isTrue);
      expect(bloc.state.secretsAccessible, isTrue);

      // Back to `inactive` (not `resumed`) so the opaque cover can be painted.
      _showAgain(tester);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);
      expect(find.byKey(const ValueKey('vault-cover')), findsOneWidget);
      expect(
        tester.element(find.byType(TextField, skipOffstage: false)),
        same(form),
      );

      clock.advance(const Duration(seconds: 10));
      tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      );
      await tester.pumpAndSettle();
      expect(bloc.state.covered, isFalse);
      expect(bloc.state.secretsAccessible, isTrue);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('setup in progress'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'background past the grace period shows the lock screen',
    (tester) async {
      final repository = _Repository();
      final clock = _FakeClock();
      var unlockCalls = 0;
      final bloc = AuthBloc(
        repository,
        now: () => clock.wall,
        monotonic: () => clock.mono,
        timerFactory: clock.create,
      );
      await _pumpGate(
        tester,
        repository,
        settings: const SecuritySettings(
          appLockEnabled: true,
          screenPrivacyEnabled: false,
          hideCodes: false,
          showNextCode: false,
          themeMode: 'system',
          accentColor: 'emerald',
          deviceAccent: null,
          onboardingComplete: true,
        ),
        child: const Scaffold(body: TextField()),
        unlockAccounts: () async => unlockCalls++ == 0,
        bloc: bloc,
      );
      expect(bloc.state.secretsAccessible, isTrue);
      await tester.enterText(find.byType(TextField), 'setup in progress');

      _background(tester);
      await tester.pump();
      expect(bloc.state.covered, isTrue);
      _showAgain(tester);
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsNothing);

      clock.advance(const Duration(seconds: 31));
      tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      );
      await tester.pumpAndSettle();
      expect(bloc.state.isLocked, isTrue);
      expect(bloc.state.secretsAccessible, isFalse);
      expect(find.text(AppLocalizationsEn().authoraLocked), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('password recovery survives replacement of the locked screen', (
    tester,
  ) async {
    final repository = _Repository();
    _stubPasswordPrompt(repository);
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
    final router = _gateShell([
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
    ]);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider.value(value: tracker),
          RepositoryProvider<SecurityRepository>.value(value: repository),
        ],
        child: BlocProvider(
          create: (_) => AuthBloc(repository)..add(const AuthEvent.load()),
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      ),
    );
    // The lock screen starts its single automatic unlock on cold start, which
    // runs the password dialog while the base screen swaps to decrypting.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TransferPasswordDialog), findsOneWidget);
    expect(find.byType(VaultDecryptingScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('vault-password-input')),
      'Vault123!',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(TransferPasswordDialog),
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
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

  testWidgets(
    'vault password fallback shows while app lock is on and dispatches recovery',
    (tester) async {
      final repository = _Repository();
      when(() => repository.hasPasswordRequester).thenReturn(false);
      when(repository.loadSettings).thenAnswer(
        (_) async => const SecuritySettings(
          appLockEnabled: true,
          vaultPasswordEnabled: true,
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
      when(() => repository.setScreenPrivacyEnabled(false))
          .thenAnswer((_) async {});
      when(repository.unlockAccounts).thenAnswer((_) async => false);
      when(repository.hasDeviceLock).thenAnswer((_) async => true);
      final pending = Completer<bool>();
      when(() => repository.recoverWithPassword(any()))
          .thenAnswer((_) => pending.future);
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
            child: MaterialApp.router(
              localizationsDelegates: appLocalizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _gateRouter(const Text('Unlocked home')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizationsEn();
      await tester.ensureVisible(
        find.byKey(const ValueKey('vault-use-password')),
      );
      expect(find.text(l10n.useVaultPassword), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('vault-use-password')));
      await tester.pump();
      expect(
        tester
            .widget<TextButton>(
              find.byKey(const ValueKey('vault-use-password')),
            )
            .onPressed,
        isNull,
      );
      pending.complete(true);
      await tester.pumpAndSettle();
      expect(find.text('Unlocked home'), findsOneWidget);
      verify(() => repository.recoverWithPassword(any())).called(1);
      verifyNever(() => repository.unlockWithPassword(any()));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Back closes the vault password dialog', (tester) async {
    final repository = _Repository();
    when(() => repository.unlockWithPassword(any())).thenAnswer((
      invocation,
    ) async {
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      return await request() == 'Vault123!';
    });
    final gate = await _pumpGate(
      tester,
      repository,
      settings: const SecuritySettings(
        appLockEnabled: true,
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
    expect(find.byType(TransferPasswordDialog), findsOneWidget);

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue);
    expect(find.byType(TransferPasswordDialog), findsNothing);
    expect(gate.bloc.state.isLocked, isTrue);
    expect(gate.bloc.state.error, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Back closes the password confirmation dialog', (tester) async {
    final repository = _Repository();
    when(() => repository.verifyVaultPassword(any())).thenAnswer((_) async {});
    final gate = await _pumpGate(tester, repository, settings: _gateUnlocked);
    final pending = gate.callbacks.confirmation!();
    await tester.pumpAndSettle();
    expect(find.byType(TransferPasswordDialog), findsOneWidget);

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue);
    expect(find.byType(TransferPasswordDialog), findsNothing);
    expect(await pending, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Back does nothing when no gate dialog is open', (tester) async {
    final repository = _Repository();
    await _pumpGate(tester, repository, settings: _gateUnlocked);
    final handled = await tester.binding.handlePopRoute();
    await tester.pump();
    expect(handled, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a real lock closes an open password dialog and the next unlock works',
    (tester) async {
      final repository = _Repository();
      _stubPasswordPrompt(repository);
      var prompts = 0;
      String? entered;
      var resolved = false;
      when(() => repository.unlockWithPassword(any())).thenAnswer((
        invocation,
      ) async {
        prompts++;
        final request =
            invocation.positionalArguments.single as Future<String?> Function();
        entered = await request();
        resolved = true;
        return entered == 'Vault123!';
      });
      final gate = await _pumpGate(
        tester,
        repository,
        settings: const SecuritySettings(
          appLockEnabled: true,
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
      expect(find.byType(TransferPasswordDialog), findsOneWidget);
      expect(prompts, 1);
      expect(gate.bloc.state.isLocked, isTrue);

      // A real background trip disables frame production, so the dialog is
      // only painted away once frames resume; the pending futures resolve as
      // soon as the lock removes the route.
      _background(tester);
      await tester.pump();
      expect(resolved, isTrue);
      expect(entered, isNull);

      // Return to `inactive` without resuming so the removal can be observed.
      _showAgain(tester);
      await tester.pumpAndSettle();
      expect(find.byType(TransferPasswordDialog), findsNothing);
      expect(find.text('Unlocked home'), findsNothing);
      expect(gate.bloc.state.isLocked, isTrue);
      expect(gate.bloc.state.secretsAccessible, isFalse);

      // Resuming starts exactly one fresh automatic prompt. Its success proves
      // `_authenticationActive` was released by the dismissed dialog.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.byType(TransferPasswordDialog), findsOneWidget);
      expect(prompts, 2);

      await tester.enterText(
        find.byKey(const ValueKey('vault-password-input')),
        'Vault123!',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(TransferPasswordDialog),
          matching: find.byType(FilledButton),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Unlocked home'), findsOneWidget);
      expect(gate.bloc.state.secretsAccessible, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('native suspension leaves an open password dialog alone', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.unlockWithPassword(any())).thenAnswer((
      invocation,
    ) async {
      final request =
          invocation.positionalArguments.single as Future<String?> Function();
      return await request() == 'Vault123!';
    });
    final gate = await _pumpGate(
      tester,
      repository,
      settings: const SecuritySettings(
        appLockEnabled: true,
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
    expect(find.byType(TransferPasswordDialog), findsOneWidget);
    final interaction = Completer<void>();
    final running = gate.tracker.run(() => interaction.future);

    _background(tester);
    await tester.pump();
    _showAgain(tester);
    await tester.pumpAndSettle();
    // A native interaction must keep the dialog open across the pause.
    expect(find.byType(TransferPasswordDialog), findsOneWidget);
    expect(find.text('Unlocked home'), findsNothing);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.byType(TransferPasswordDialog), findsOneWidget);

    interaction.complete();
    await running;
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.byKey(const ValueKey('vault-password-cancel')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('lock screen shows the vault wording when app lock is off', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.unlockWithPassword(any()))
        .thenAnswer((_) async => false);
    await _pumpGate(
      tester,
      repository,
      settings: const SecuritySettings(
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
    final l10n = AppLocalizationsEn();
    expect(find.text(l10n.vaultPasswordUnlockSubtitle), findsOneWidget);
    expect(find.byIcon(LucideIcons.keyRound), findsOneWidget);
    expect(find.byIcon(LucideIcons.grid2x2), findsNothing);
    expect(find.byIcon(LucideIcons.fingerprint), findsNothing);
  });

  testWidgets('lock screen keeps the identity wording for biometric unlock', (
    tester,
  ) async {
    final repository = _Repository();
    await _pumpGate(
      tester,
      repository,
      settings: const SecuritySettings(
        appLockEnabled: true,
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
    final l10n = AppLocalizationsEn();
    expect(find.text(l10n.verifyIdentity), findsOneWidget);
    expect(find.byIcon(LucideIcons.fingerprint), findsOneWidget);
    expect(find.byIcon(LucideIcons.grid2x2), findsNothing);
  });

  const deviceLockRemovedSettings = SecuritySettings(
    appLockEnabled: true,
    vaultPasswordEnabled: true,
    screenPrivacyEnabled: false,
    hideCodes: false,
    showNextCode: false,
    themeMode: 'system',
    accentColor: 'emerald',
    deviceAccent: null,
    onboardingComplete: true,
  );

  testWidgets(
    'lock screen explains a removed phone lock and checks the device once',
    (tester) async {
      final repository = _Repository();
      when(() => repository.unlockWithPassword(any()))
          .thenAnswer((_) async => false);
      final gate = await _pumpGate(
        tester,
        repository,
        settings: deviceLockRemovedSettings,
        hasDeviceLock: false,
      );
      final l10n = AppLocalizationsEn();
      expect(
        find.byKey(const ValueKey('device-lock-removed-notice')),
        findsOneWidget,
      );
      expect(find.text(l10n.deviceLockRemovedNotice), findsOneWidget);

      // A state refresh rebuilds the lock screen without repeating the check,
      // so the single call below covers the whole lock-screen appearance.
      gate.bloc.add(const AuthEvent.refresh());
      await tester.pumpAndSettle();
      expect(find.text(l10n.deviceLockRemovedNotice), findsOneWidget);
      verify(repository.hasDeviceLock).called(1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('lock screen omits the removed-lock note while the lock exists', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.unlockWithPassword(any()))
        .thenAnswer((_) async => false);
    await _pumpGate(
      tester,
      repository,
      settings: deviceLockRemovedSettings,
    );
    expect(
      find.byKey(const ValueKey('device-lock-removed-notice')),
      findsNothing,
    );
    expect(
      find.text(AppLocalizationsEn().deviceLockRemovedNotice),
      findsNothing,
    );
    verify(repository.hasDeviceLock).called(1);
    expect(tester.takeException(), isNull);
  });

  for (final testCase in <(String, SecuritySettings)>[
    (
      'no vault password is set',
      const SecuritySettings(
        appLockEnabled: true,
        screenPrivacyEnabled: false,
        hideCodes: false,
        showNextCode: false,
        themeMode: 'system',
        accentColor: 'emerald',
        deviceAccent: null,
        onboardingComplete: true,
      ),
    ),
    (
      'app lock is off',
      const SecuritySettings(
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
    ),
  ]) {
    testWidgets('lock screen omits the removed-lock note when ${testCase.$1}', (
      tester,
    ) async {
      final repository = _Repository();
      when(() => repository.unlockWithPassword(any()))
          .thenAnswer((_) async => false);
      await _pumpGate(
        tester,
        repository,
        settings: testCase.$2,
        hasDeviceLock: false,
      );
      expect(
        find.byKey(const ValueKey('device-lock-removed-notice')),
        findsNothing,
      );
      verifyNever(repository.hasDeviceLock);
      expect(tester.takeException(), isNull);
    });
  }

  const orphanedSettings = SecuritySettings(
    appLockEnabled: true,
    vaultPasswordEnabled: true,
    biometricUnlockEnabled: true,
    screenPrivacyEnabled: false,
    hideCodes: false,
    showNextCode: false,
    themeMode: 'system',
    accentColor: 'emerald',
    deviceAccent: null,
    onboardingComplete: true,
    vaultMissing: true,
  );

  testWidgets(
    'orphaned vault hides unlock options and shows the reset action',
    (
      tester,
    ) async {
      final repository = _Repository();
      when(repository.resetOrphanedVault).thenAnswer((_) async {});
      await _pumpGate(tester, repository, settings: orphanedSettings);
      final l10n = AppLocalizationsEn();

      expect(find.text(l10n.vaultMissingTitle), findsOneWidget);
      expect(find.text(l10n.vaultMissingExplanation), findsOneWidget);
      expect(find.byKey(const ValueKey('vault-unlock')), findsNothing);
      expect(find.byKey(const ValueKey('vault-use-pin')), findsNothing);
      expect(find.byKey(const ValueKey('vault-use-password')), findsNothing);
      expect(find.byKey(const ValueKey('vault-reset')), findsOneWidget);
      verifyNever(repository.resetOrphanedVault);
      verifyNever(repository.unlockAccounts);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('reset requires confirmation and cancel does nothing', (
    tester,
  ) async {
    final repository = _Repository();
    when(repository.resetOrphanedVault).thenAnswer((_) async {});
    await _pumpGate(tester, repository, settings: orphanedSettings);
    final l10n = AppLocalizationsEn();

    await tester.tap(find.byKey(const ValueKey('vault-reset')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.vaultResetConfirmTitle), findsOneWidget);
    expect(find.text(l10n.vaultResetConfirmMessage), findsOneWidget);
    verifyNever(repository.resetOrphanedVault);

    await tester.tap(find.byKey(const ValueKey('vault-reset-cancel')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.vaultResetConfirmTitle), findsNothing);
    expect(find.byKey(const ValueKey('vault-reset')), findsOneWidget);
    verifyNever(repository.resetOrphanedVault);
    expect(tester.takeException(), isNull);
  });

  testWidgets('only the dialog confirm dispatches the reset', (tester) async {
    final repository = _Repository();
    when(repository.resetOrphanedVault).thenAnswer((_) async {});
    await _pumpGate(tester, repository, settings: orphanedSettings);

    await tester.tap(find.byKey(const ValueKey('vault-reset')));
    await tester.pumpAndSettle();
    verifyNever(repository.resetOrphanedVault);

    await tester.tap(find.byKey(const ValueKey('vault-reset-confirm')));
    await tester.pumpAndSettle();
    verify(repository.resetOrphanedVault).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lock keeps the router back stack beneath the lock screen', (
    tester,
  ) async {
    final repository = _Repository();
    when(() => repository.hasPasswordRequester).thenReturn(false);
    when(repository.loadSettings).thenAnswer(
      (_) async => const SecuritySettings(
        appLockEnabled: true,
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
    when(repository.unlockAccounts).thenAnswer((_) async => true);
    when(repository.finalizeAccountUnlock).thenAnswer((_) async {});
    when(repository.hasDeviceLock).thenAnswer((_) async => true);
    final tracker = NativeInteractionTracker();
    final auth = AuthBloc(repository)..add(const AuthEvent.load());
    addTearDown(tracker.dispose);
    addTearDown(auth.close);
    final router = _gateShell([
      GoRoute(
        path: '/',
        builder: (context, state) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => context.push('/settings'),
              child: const Text('Home'),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/settings',
        builder: (_, _) => const Scaffold(body: Text('Settings')),
      ),
    ]);
    await tester.pumpWidget(
      MultiRepositoryProvider(
        providers: [
          RepositoryProvider<NativeInteractionTracker>.value(value: tracker),
          RepositoryProvider<SecurityRepository>.value(value: repository),
        ],
        child: BlocProvider.value(
          value: auth,
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    auth.add(const AuthEvent.lock(immediate: true));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsNothing);

    // Back while locked is consumed, not applied to the hidden router.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();

    auth.add(const AuthEvent.resume());
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);

    final handled = await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(handled, isTrue);
    expect(find.text('Home'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
