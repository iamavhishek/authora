import 'dart:async';

import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/ui/core/auth_error_text.dart';
import 'package:authora/ui/core/authora_logo.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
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
  final _gateNavigator = GlobalKey<NavigatorState>();
  final List<Route<dynamic>> _gateRoutes = [];
  SecurityRepository? _promptRepository;
  NativeInteractionTracker? _tracker;
  AppLifecycleState? _lifecycle;
  Timer? _nativeCompletionCheck;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
    final overlay = _gateNavigator.currentState?.overlay;
    if (!mounted || overlay == null) return null;
    // This navigator survives lock-screen/decryption transitions.
    return _pushGateRoute<String>(
      DialogRoute<String>(
        context: overlay.context,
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
    final overlay = _gateNavigator.currentState?.overlay;
    if (overlay == null) return false;
    final repository = context.read<SecurityRepository>();
    final result = await _pushGateRoute<String>(
      DialogRoute<String>(
        context: overlay.context,
        barrierDismissible: false,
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
    final navigator = _gateNavigator.currentState;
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
    final navigator = _gateNavigator.currentState;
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
    _dismissGateDialogs();
    _nativeCompletionCheck?.cancel();
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    if (_gateRoutes.isNotEmpty) {
      final navigator = _gateNavigator.currentState;
      if (navigator != null) {
        // A busy gate dialog denies the pop through its PopScope; the back press
        // is still consumed here so the app does not exit.
        await navigator.maybePop();
      }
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
      useRootNavigator: true,
      cancelKey: const ValueKey('vault-reset-cancel'),
      confirmKey: const ValueKey('vault-reset-confirm'),
    );
    if (!confirmed || !mounted) return;
    bloc.add(const AuthEvent.resetVault());
  }

  @override
  Widget build(
    BuildContext context,
  ) => Navigator(
    key: _gateNavigator,
    pages: [
      MaterialPage<void>(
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
            final l10n = context.l10n;
            final missing = state.vaultMissing;
            final vaultOnly =
                !state.appLockEnabled && state.vaultPasswordEnabled;
            final unlockIcon = vaultOnly
                ? LucideIcons.keyRound
                : LucideIcons.fingerprint;
            return _withAppLayer(
              overlay: Navigator(
                pages: [
                  MaterialPage<void>(
                    child: Builder(
                      builder: (context) => Scaffold(
                        body: SafeArea(
                          child: Center(
                            child: SingleChildScrollView(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 400,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 32,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 44,
                                        backgroundColor: Theme.of(context)
                                            .colorScheme
                                            .primaryContainer,
                                        child: const AuthoraLogo(size: 56),
                                      ),
                                      const SizedBox(height: 24),
                                      Text(
                                        missing
                                            ? l10n.vaultMissingTitle
                                            : l10n.authoraLocked,
                                        style: const TextStyle(
                                          fontSize: 26,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        missing
                                            ? l10n.vaultMissingExplanation
                                            : vaultOnly
                                            ? l10n.vaultPasswordUnlockSubtitle
                                            : l10n.verifyIdentity,
                                        textAlign: TextAlign.center,
                                      ),
                                      DeviceLockRemovedNotice(
                                        show:
                                            !missing &&
                                            state.appLockEnabled &&
                                            !state.biometricUnlockEnabled &&
                                            state.vaultPasswordEnabled,
                                      ),
                                      if (state.error != null &&
                                          !(missing &&
                                              state.error ==
                                                  AuthError.vaultMissing)) ...[
                                        const SizedBox(height: 16),
                                        Text(
                                          authErrorText(l10n, state.error!),
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .error,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 24),
                                      if (missing) ...[
                                        FilledButton.icon(
                                          key: const ValueKey('vault-reset'),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Theme.of(
                                              context,
                                            ).colorScheme.error,
                                            foregroundColor: Theme.of(
                                              context,
                                            ).colorScheme.onError,
                                          ),
                                          onPressed:
                                              state.activity ==
                                                  AuthActivity.authenticating
                                              ? null
                                              : () =>
                                                    _confirmVaultReset(context),
                                          icon: const Icon(
                                            LucideIcons.refreshCw,
                                          ),
                                          label: Text(l10n.vaultResetAction),
                                        ),
                                      ] else ...[
                                        FilledButton.icon(
                                          key: const ValueKey('vault-unlock'),
                                          onPressed:
                                              state.activity ==
                                                  AuthActivity.authenticating
                                              ? null
                                              : () => context.read<AuthBloc>().add(
                                                  state.lifecycle ==
                                                          AuthLifecycle.failed
                                                      ? const AuthEvent.load()
                                                      : AuthEvent.unlock(
                                                          requestPassword:
                                                              state
                                                                  .vaultPasswordEnabled
                                                              ? _requestVaultPassword
                                                              : null,
                                                        ),
                                                ),
                                          icon: Icon(unlockIcon),
                                          label: Text(
                                            state.activity ==
                                                    AuthActivity.authenticating
                                                ? l10n.authenticating
                                                : state.lifecycle ==
                                                      AuthLifecycle.failed
                                                ? l10n.retry
                                                : l10n.unlock,
                                          ),
                                        ),
                                        if (state.appLockEnabled &&
                                            state.vaultPasswordEnabled)
                                          TextButton(
                                            key: const ValueKey(
                                              'vault-use-password',
                                            ),
                                            onPressed:
                                                state.activity ==
                                                    AuthActivity.authenticating
                                                ? null
                                                : () => context
                                                      .read<AuthBloc>()
                                                      .add(
                                                        AuthEvent.unlock(
                                                          useVaultPassword:
                                                              true,
                                                          requestPassword:
                                                              _requestVaultPassword,
                                                        ),
                                                      ),
                                            child: Text(
                                              l10n.useVaultPassword,
                                            ),
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
                onDidRemovePage: (_) {},
              ),
              visible: false,
            );
          },
        ),
      ),
    ],
    onDidRemovePage: (_) {},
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
