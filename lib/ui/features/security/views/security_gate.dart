import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
      context.read<SecurityQueryBloc>().add(const SecurityQueryEvent.lock());
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
    builder: (context, state) {
      if (state.status == SecurityQueryStatus.initial ||
          state.status == SecurityQueryStatus.loading) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      } else if (!state.isLocked) {
        return widget.child;
      }
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    child: const Icon(Icons.lock_rounded, size: 44),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Authly is locked',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Verify your identity to view your codes.',
                    textAlign: TextAlign.center,
                  ),
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed:
                        state.status == SecurityQueryStatus.authenticating
                        ? null
                        : () => context.read<SecurityQueryBloc>().add(
                            const SecurityQueryEvent.unlock(),
                          ),
                    icon: const Icon(Icons.fingerprint_rounded),
                    label: Text(
                      state.status == SecurityQueryStatus.authenticating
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
