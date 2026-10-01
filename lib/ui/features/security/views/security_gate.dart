import 'package:flutter/material.dart';

import '../view_models/security_view_model.dart';

class SecurityGate extends StatefulWidget {
  const SecurityGate({super.key, required this.viewModel, required this.child});
  final SecurityViewModel viewModel;
  final Widget child;

  @override
  State<SecurityGate> createState() => _SecurityGateState();
}

class _SecurityGateState extends State<SecurityGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      widget.viewModel.lock();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.viewModel,
    builder: (context, _) {
      if (widget.viewModel.isLoading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (!widget.viewModel.isLocked) return widget.child;
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    child: const Icon(Icons.lock_rounded, size: 44),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Authly is locked',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Verify your identity to view your codes.',
                    textAlign: TextAlign.center,
                  ),
                  if (widget.viewModel.error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      widget.viewModel.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: widget.viewModel.isAuthenticating
                        ? null
                        : widget.viewModel.unlock,
                    icon: const Icon(Icons.fingerprint_rounded),
                    label: Text(
                      widget.viewModel.isAuthenticating
                          ? 'Authenticating…'
                          : 'Unlock',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
