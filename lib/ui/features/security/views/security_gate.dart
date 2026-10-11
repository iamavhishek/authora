import 'package:flutter/material.dart';
import 'package:auth_app/data/repositories/security_repository.dart';
import 'package:auth_app/ui/features/security/views/app_pin_dialog.dart';
import 'package:auth_app/ui/features/security/views/vault_decrypting_screen.dart';
import 'package:auth_app/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:auth_app/ui/core/tokn_logo.dart';
import 'package:auth_app/ui/features/splash/views/splash_screen.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:auth_app/presentation/auth/bloc/auth_event.dart';
import 'package:auth_app/presentation/auth/bloc/auth_state.dart';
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
  final _pinNavigator = GlobalKey<NavigatorState>();
  bool _pinDialogOpen = false;
  AuthBloc? _security;
  NativeInteractionTracker? _tracker;
  AppLifecycleState? _lifecycle;
  Timer? _nativeCompletionCheck;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final security = context.read<AuthBloc>();
    if (!identical(security, _security)) {
      _security?.setPinAuthentication(null);
      _security = security;
      security.setPinAuthentication(_requestPin);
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

  Future<bool> _requestPin() async {
    if (_pinDialogOpen) return false;
    while (mounted && !_splashComplete) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    if (!mounted || _pinNavigator.currentState?.overlay == null) return false;
    _pinDialogOpen = true;
    try {
      final repository = context.read<SecurityRepository>();
      final result = await showDialog<String>(
        context: _pinNavigator.currentState!.overlay!.context,
        barrierDismissible: false,
        builder: (_) => AppPinDialog(verify: repository.verifyAppPin),
      );
      return result == 'verified';
    } finally {
      _pinDialogOpen = false;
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
    _security?.setPinAuthentication(null);
    _nativeCompletionCheck?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (state == AppLifecycleState.resumed) {
      _nativeCompletionCheck?.cancel();
      context.read<AuthBloc>().add(const AuthEvent.resume());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (_pinDialogOpen) _pinNavigator.currentState?.pop();
      final security = context.read<AuthBloc>();
      if (context.read<NativeInteractionTracker>().isActive &&
          state != AppLifecycleState.detached) {
        security.suspendForNativeInteraction();
      } else {
        security.add(const AuthEvent.lock());
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => Navigator(
    key: _pinNavigator,
    pages: [
      MaterialPage<void>(
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (!_splashComplete ||
                state.status == AuthStatus.initial ||
                state.status == AuthStatus.loading) {
              return SplashScreen(
                onComplete: () {
                  if (mounted) setState(() => _splashComplete = true);
                },
              );
            } else if (state.status == AuthStatus.decrypting) {
              return const VaultDecryptingScreen();
            } else if (!state.isLocked) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Offstage(
                    offstage: state.nativeSuspended,
                    child: widget.child,
                  ),
                  if (state.nativeSuspended)
                    const Scaffold(body: SizedBox.expand()),
                ],
              );
            }
            final l10n = context.l10n;
            return Navigator(
              pages: [
                MaterialPage<void>(
                  child: Builder(
                    builder: (context) => Scaffold(
                      body: SafeArea(
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 32,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 44,
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                  child: const ToknLogo(size: 56),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  l10n.toknLocked,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  state.appPinEnabled &&
                                          !state.biometricUnlockEnabled
                                      ? l10n.pinUnlockHint
                                      : state.vaultPasswordEnabled &&
                                            !state.appLockEnabled
                                      ? l10n.vaultPasswordUnlockSubtitle
                                      : l10n.verifyIdentity,
                                  textAlign: TextAlign.center,
                                ),
                                if (state.errorMessage != null) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    localizeMessage(l10n, state.errorMessage),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 24),
                                FilledButton.icon(
                                  key: const ValueKey('vault-unlock'),
                                  onPressed:
                                      state.status == AuthStatus.authenticating
                                      ? null
                                      : () => context.read<AuthBloc>().add(
                                          state.status == AuthStatus.error
                                              ? const AuthEvent.load()
                                              : AuthEvent.unlock(
                                                  requestPassword:
                                                      state.vaultPasswordEnabled
                                                      ? () async {
                                                          if (!mounted) {
                                                            return null;
                                                          }
                                                          return showDialog<
                                                            String
                                                          >(
                                                            context: context,
                                                            useRootNavigator:
                                                                false,
                                                            builder: (_) =>
                                                                const TransferPasswordDialog(
                                                                  creating:
                                                                      false,
                                                                  vault: true,
                                                                ),
                                                          );
                                                        }
                                                      : null,
                                                ),
                                        ),
                                  icon: Icon(
                                    state.appPinEnabled &&
                                            !state.biometricUnlockEnabled
                                        ? LucideIcons.grid2x2
                                        : LucideIcons.fingerprint,
                                  ),
                                  label: Text(
                                    state.status == AuthStatus.authenticating
                                        ? l10n.authenticating
                                        : state.status == AuthStatus.error
                                        ? l10n.retry
                                        : l10n.unlock,
                                  ),
                                ),
                                if (state.appPinEnabled &&
                                    state.appLockEnabled &&
                                    state.biometricUnlockEnabled)
                                  TextButton.icon(
                                    key: const ValueKey('vault-use-pin'),
                                    onPressed:
                                        state.status ==
                                            AuthStatus.authenticating
                                        ? null
                                        : () => context.read<AuthBloc>().add(
                                            AuthEvent.unlock(
                                              usePin: true,
                                              requestPassword:
                                                  state.vaultPasswordEnabled
                                                  ? () => showDialog<String>(
                                                      context: context,
                                                      useRootNavigator: false,
                                                      builder: (_) =>
                                                          const TransferPasswordDialog(
                                                            creating: false,
                                                            vault: true,
                                                          ),
                                                    )
                                                  : null,
                                            ),
                                          ),
                                    icon: const Icon(LucideIcons.grid2x2),
                                    label: Text(l10n.usePin),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              onDidRemovePage: (_) {},
            );
          },
        ),
      ),
    ],
    onDidRemovePage: (_) {},
  );
}
