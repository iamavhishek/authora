import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Mirrors the root composition in `lib/app.dart`: a successful security
/// mutation refreshes the security read model once, and a completed vault
/// setup also asks the auth session to re-read the persisted flags.
class SecurityMutationSync extends StatelessWidget {
  const SecurityMutationSync({super.key, required this.child});
  final Widget child;

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SecurityMutationBloc, SecurityMutationState>(
    listenWhen: (previous, current) => previous.status != current.status,
    listener: (context, state) {
      if (state.status == SecurityMutationStatus.failure) {
        // Rolled-back storage must replace any optimistic UI.
        context.read<SecurityQueryBloc>().add(
          const SecurityQueryEvent.refresh(),
        );
        return;
      }
      if (state.status != SecurityMutationStatus.success) return;
      context.read<SecurityQueryBloc>().add(
        const SecurityQueryEvent.refresh(),
      );
      // Only vault setup touches auth state; reading AuthBloc lazily keeps
      // widget tests that do not provide it working.
      if (state.operation == SecurityMutationOperation.vaultSetup) {
        context.read<AuthBloc>().add(const AuthEvent.refresh());
      }
    },
    child: child,
  );
}
