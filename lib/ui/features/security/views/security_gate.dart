import 'dart:async';

import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/ui/core/auth_error_text.dart';
import 'package:authora/ui/core/authora_logo.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:authora/ui/core/design/app_status_view.dart';
import 'package:authora/ui/features/security/views/device_lock_removed_notice.dart';
import 'package:authora/ui/features/security/views/vault_decrypting_screen.dart';
import 'package:authora/ui/features/splash/views/splash_screen.dart';
import 'package:authora/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SecurityGate extends StatefulWidget {
  const SecurityGate({super.key, required this.child});
  final Widget child;
  @override
  State<SecurityGate> createState() => _SecurityGateState();
}

class _SecurityGateState extends State<SecurityGate>
    with WidgetsBindingObserver {
  bool _splashComplete = false;
  bool _appMounted = false;

  /// The router's root navigator. The gate's prompts open on it, above the
  /// lock screen; the app's own pages and sheets live in the shell below.
  NavigatorState? _rootNavigator;
  final List<Route<dynamic>> _gateRoutes = [];
  SecurityRepository? _promptRepository;
  NativeInteractionTracker? _tracker;
  AppLifecycleState? _lifecycle;
  Timer? _nativeCompletionCheck;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rootNavigator = Navigator.of(context, rootNavigator: true);
    final repository = context.read<SecurityRepository>();
    if (!identical(repository, _promptRepository)) {
      _promptRepository?.setPasswordConfirmation(null);
      _promptRepository?.setPasswordRequester(null);
      _promptRepository = repository;
      repository.setPasswordConfirmation(_confirmVaultPassword);
      repository.setPasswordRequester(_requestVaultPassword);
    }
    final tracker = context.read<NativeInteractionTracker>();
    if (identical(tracker, _tracker)) return;
    _tracker?.removeListener(_nativeInteractionFinished);
    _tracker = tracker;
    tracker.addListener(_nativeInteractionFinished);
  }

  void _nativeInteractionFinished() {
    if (!mounted) return;
    _nativeCompletionCheck?.cancel();
    _nativeCompletionCheck = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || _tracker!.isActive) return;
      if (_lifecycle == AppLifecycleState.paused ||
          _lifecycle == AppLifecycleState.detached) {
        context.read<AuthBloc>().add(const AuthEvent.lock());
      }
    });
  }

  Future<String?> _requestVaultPassword() async {
    if (!mounted) return null;
    // The root navigator survives lock-screen/decryption transitions.
    return _pushGateRoute<String>(
      adaptivePopupRoute<String>(
        context: context,
        builder: (_) =>
            const TransferPasswordDialog(creating: false, vault: true),
      ),
    );
  }

  /// Confirms the vault password for a sensitive action when no screen lock
  /// is available. The dialog's own verify step ensures a wrong password
  /// shows the "incorrect password" message instead of a success.
  Future<bool> _confirmVaultPassword() async {
    while (mounted && !_splashComplete) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted) return false;
    final repository = context.read<SecurityRepository>();
    final result = await _pushGateRoute<String>(
      adaptivePopupRoute<String>(
        context: context,
        isDismissible: false,
        builder: (_) => TransferPasswordDialog(
          creating: false,
          vault: true,
          verifyPassword: repository.verifyVaultPassword,
        ),
      ),
    );
    return result != null;
  }

  /// Pushes a gate-owned dialog route while remembering it so a background lock
  /// can remove every open dialog instead of popping an arbitrary route.
  Future<T?> _pushGateRoute<T>(Route<T> route) async {
    final navigator = _rootNavigator;
    if (navigator == null) return null;
    _gateRoutes.add(route);
    try {
      return await navigator.push(route);
    } finally {
      _gateRoutes.remove(route);
    }
  }

  /// Removes every tracked gate dialog. [NavigatorState.removeRoute] completes
  /// the route's `popped` future (with its `currentResult`, i.e. null here), so
  /// the awaiting request resolves as a cancellation.
  void _dismissGateDialogs() {
    final navigator = _rootNavigator;
    final routes = List<Route<dynamic>>.of(_gateRoutes);
    _gateRoutes.clear();
    if (navigator == null) return;
    for (final route in routes) {
      if (route.isActive) navigator.removeRoute(route);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null) didChangeAppLifecycleState(lifecycle);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tracker?.removeListener(_nativeInteractionFinished);
    _promptRepository?.setPasswordConfirmation(null);
    _promptRepository?.setPasswordRequester(null);
    _gateRoutes.clear();
    _nativeCompletionCheck?.cancel();
    super.dispose();
  }

  /// Asked before the router, which would pop a page hidden by the gate.
  Future<bool> _onBack() async {
    final navigator = _rootNavigator;
    if (navigator != null && navigator.canPop()) {
      // A busy gate dialog denies the pop through its PopScope; the back press
      // is still consumed here so the app does not exit.
      await navigator.maybePop();
      return true;
    }
    // Never let a hidden router pop its stack while the gate covers it.
    final page = context.read<AuthBloc>().state.page;
    return page != AuthPage.app && page != AuthPage.onboarding;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (state == AppLifecycleState.resumed) {
      _nativeCompletionCheck?.cancel();
      context.read<AuthBloc>().add(const AuthEvent.resume());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      final security = context.read<AuthBloc>();
      if (context.read<NativeInteractionTracker>().isActive &&
          state != AppLifecycleState.detached) {
        security.suspendForNativeInteraction();
      } else {
        _dismissGateDialogs();
        security.add(
          AuthEvent.lock(immediate: state == AppLifecycleState.detached),
        );
      }
    }
  }

  Future<void> _confirmVaultReset(BuildContext context) async {
    final l10n = context.l10n;
    final bloc = context.read<AuthBloc>();
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.vaultResetConfirmTitle,
      message: l10n.vaultResetConfirmMessage,
      confirmLabel: l10n.vaultResetConfirmAction,
      cancelLabel: l10n.cancel,
      destructive: true,
      cancelKey: const ValueKey('vault-reset-cancel'),
      confirmKey: const ValueKey('vault-reset-confirm'),
    );
    if (!confirmed || !mounted) return;
    bloc.add(const AuthEvent.resetVault());
  }

  @override
  Widget build(BuildContext context) => BackButtonListener(
    onBackButtonPressed: _onBack,
    child: BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final page = state.page;
        if (page == AuthPage.app || page == AuthPage.onboarding) {
          _appMounted = true;
        }
        if (!_splashComplete || page == AuthPage.splash) {
          return _withAppLayer(
            overlay: SplashScreen(
              onComplete: () {
                if (mounted) setState(() => _splashComplete = true);
              },
            ),
            visible: false,
          );
        } else if (state.activity == AuthActivity.decrypting) {
          return _withAppLayer(
            overlay: const VaultDecryptingScreen(),
            visible: false,
          );
        } else if (page == AuthPage.onboarding || page == AuthPage.app) {
          final covered = state.nativeSuspended || state.covered;
          return _withAppLayer(
            overlay: covered
                ? const Scaffold(
                    key: ValueKey('vault-cover'),
                    body: SizedBox.expand(),
                  )
                : null,
            visible: !covered,
          );
        }
        return _withAppLayer(
          // Takes focus away from any field on the page being covered.
          overlay: FocusScope(
            autofocus: true,
            child: Scaffold(
              body: SafeArea(
                child: _LockView(
                  state: state,
                  onReset: () => _confirmVaultReset(context),
                  onRequestPassword: _requestVaultPassword,
                ),
              ),
            ),
          ),
          visible: false,
        );
      },
    ),
  );

  /// Keeps the app (and its router stack) mounted under the lock/decrypt/splash
  /// overlay. Replacing the subtree instead would drop Home -> Settings and
  /// leave the next screen with no back target.
  Widget _withAppLayer({required Widget? overlay, required bool visible}) {
    if (!_appMounted) return overlay ?? const SizedBox.shrink();
    return Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          offstage: !visible,
          child: TickerMode(enabled: visible, child: widget.child),
        ),
        ?overlay,
      ],
    );
  }
}

/// One question, one main button. The password is the quieter second way in.
class _LockView extends StatelessWidget {
  const _LockView({
    required this.state,
    required this.onReset,
    required this.onRequestPassword,
  });

  final AuthState state;
  final VoidCallback onReset;
  final Future<String?> Function() onRequestPassword;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final missing = state.vaultMissing;
    final vaultOnly = !state.appLockEnabled && state.vaultPasswordEnabled;
    final busy = state.activity == AuthActivity.authenticating;
    final failed = state.lifecycle == AuthLifecycle.failed;
    final error = missing && state.error == AuthError.vaultMissing
        ? null
        : state.error;
    void send(AuthEvent event) => context.read<AuthBloc>().add(event);
    return AppStatusView(
      leading: const AuthoraLogo(size: 64),
      title: missing ? l10n.vaultMissingTitle : l10n.authoraLocked,
      message: missing
          ? l10n.vaultMissingExplanation
          : vaultOnly
          ? l10n.vaultPasswordUnlockSubtitle
          : l10n.verifyIdentity,
      children: [
        DeviceLockRemovedNotice(
          show:
              !missing &&
              state.appLockEnabled &&
              !state.biometricUnlockEnabled &&
              state.vaultPasswordEnabled,
        ),
        if (error != null) ...[
          Semantics(
            liveRegion: true,
            child: AppBanner(
              tone: AppBannerTone.danger,
              message: authErrorText(l10n, error),
            ),
          ),
          const SizedBox(height: Space.s2),
        ],
        if (missing)
          FilledButton(
            key: const ValueKey('vault-reset'),
            style: FilledButton.styleFrom(
              backgroundColor: context.scheme.error,
              foregroundColor: context.scheme.onError,
            ),
            onPressed: busy ? null : onReset,
            child: Text(l10n.vaultResetAction),
          )
        else ...[
          FilledButton.icon(
            key: const ValueKey('vault-unlock'),
            onPressed: busy
                ? null
                : () => send(
                    failed
                        ? const AuthEvent.load()
                        : AuthEvent.unlock(
                            requestPassword: state.vaultPasswordEnabled
                                ? onRequestPassword
                                : null,
                          ),
                  ),
            icon: Icon(
              vaultOnly ? LucideIcons.keyRound : LucideIcons.fingerprint,
            ),
            label: Text(
              busy
                  ? l10n.authenticating
                  : failed
                  ? l10n.retry
                  : l10n.unlock,
            ),
          ),
          if (state.appLockEnabled && state.vaultPasswordEnabled) ...[
            const SizedBox(height: Space.s1),
            TextButton(
              key: const ValueKey('vault-use-password'),
              onPressed: busy
                  ? null
                  : () => send(
                      AuthEvent.unlock(
                        useVaultPassword: true,
                        requestPassword: onRequestPassword,
                      ),
                    ),
              child: Text(l10n.useVaultPassword),
            ),
          ],
        ],
      ],
    );
  }
}
