import 'package:flutter/material.dart';
import 'package:auth_app/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:auth_app/ui/core/tokn_logo.dart';
import 'package:auth_app/ui/features/splash/views/splash_screen.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';

class SecurityGate extends StatefulWidget {
  const SecurityGate({super.key, required this.child});
  final Widget child;
  @override
  State<SecurityGate> createState() => _SecurityGateState();
}

class _SecurityGateState extends State<SecurityGate>
    with WidgetsBindingObserver {
  bool _splashComplete = false;
  NativeInteractionTracker? _tracker;
  AppLifecycleState? _lifecycle;
  Timer? _nativeCompletionCheck;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
        context.read<SecurityQueryBloc>().add(const SecurityQueryEvent.lock());
      }
    });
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
    _nativeCompletionCheck?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
    if (state == AppLifecycleState.resumed) {
      _nativeCompletionCheck?.cancel();
      context.read<SecurityQueryBloc>().add(const SecurityQueryEvent.resume());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      final security = context.read<SecurityQueryBloc>();
      if (context.read<NativeInteractionTracker>().isActive &&
          state != AppLifecycleState.detached) {
        security.suspendForNativeInteraction();
      } else {
        security.add(const SecurityQueryEvent.lock());
      }
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
    builder: (context, state) {
      if (!_splashComplete ||
          state.status == SecurityQueryStatus.initial ||
          state.status == SecurityQueryStatus.loading) {
        return SplashScreen(
          onComplete: () {
            if (mounted) setState(() => _splashComplete = true);
          },
        );
      } else if (!state.isLocked) {
        return widget.child;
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
                            state.vaultPasswordEnabled && !state.appLockEnabled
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
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            key: const ValueKey('vault-unlock'),
                            onPressed:
                                state.status ==
                                    SecurityQueryStatus.authenticating
                                ? null
                                : () => context.read<SecurityQueryBloc>().add(
                                    state.status == SecurityQueryStatus.error
                                        ? const SecurityQueryEvent.load()
                                        : SecurityQueryEvent.unlock(
                                            requestPassword:
                                                state.vaultPasswordEnabled
                                                ? () async {
                                                    if (!mounted) return null;
                                                    return showDialog<String>(
                                                      context: context,
                                                      builder: (_) =>
                                                          const TransferPasswordDialog(
                                                            creating: false,
                                                            vault: true,
                                                          ),
                                                    );
                                                  }
                                                : null,
                                          ),
                                  ),
                            icon: Icon(
                              state.vaultPasswordEnabled
                                  ? Icons.lock_outline_rounded
                                  : Icons.fingerprint_rounded,
                            ),
                            label: Text(
                              state.status == SecurityQueryStatus.authenticating
                                  ? l10n.authenticating
                                  : state.status == SecurityQueryStatus.error
                                  ? l10n.retry
                                  : l10n.unlock,
                            ),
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
  );
}
