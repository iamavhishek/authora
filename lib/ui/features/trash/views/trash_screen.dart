import 'package:auth_app/domain/models/account_summary.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_bloc.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:auth_app/presentation/trash/bloc/query/trash_query_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<SecurityQueryBloc, SecurityQueryState>(
        listenWhen: (previous, current) =>
            previous.status != current.status ||
            previous.isLocked != current.isLocked ||
            previous.secretsAccessible != current.secretsAccessible,
        listener: (context, state) => context.read<TrashQueryBloc>().add(
          state.secretsAccessible
              ? const TrashQueryEvent.load()
              : const TrashQueryEvent.clear(),
        ),
      ),
      BlocListener<AuthenticatorMutationBloc, AuthenticatorMutationState>(
        listener: (context, state) {
          if (state.status == AuthenticatorMutationStatus.success) {
            context.read<TrashQueryBloc>().add(const TrashQueryEvent.refresh());
            context.read<AuthenticatorQueryBloc>().add(
              const AuthenticatorQueryEvent.refresh(),
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message ?? 'Trash updated.')),
            );
          } else if (state.status == AuthenticatorMutationStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message ?? 'Could not update Trash.'),
              ),
            );
          }
        },
      ),
    ],
    child: Scaffold(
      appBar: AppBar(title: const Text('Trash')),
      body: BlocBuilder<TrashQueryBloc, TrashQueryState>(
        builder: (context, state) {
          if (state.status == TrashQueryStatus.loading ||
              state.status == TrashQueryStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.status == TrashQueryStatus.error) {
            return Center(
              child: Text(state.errorMessage ?? 'Could not load Trash.'),
            );
          } else if (state.accounts.isEmpty) {
            return const _EmptyTrash();
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: state.accounts.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) => _TrashCard(
              account: state.accounts[index],
            ),
          );
        },
      ),
    ),
  );
}

class _TrashCard extends StatelessWidget {
  const _TrashCard({required this.account});
  final AccountSummary account;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.errorContainer,
            child: Icon(
              Icons.delete_outline_rounded,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.issuer,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  account.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Restore',
            onPressed: () => context.read<AuthenticatorMutationBloc>().add(
              AuthenticatorMutationEvent.restore(account.id),
            ),
            icon: const Icon(Icons.restore_rounded),
          ),
          IconButton(
            tooltip: 'Delete permanently',
            onPressed: () => _confirmDelete(context),
            icon: Icon(
              Icons.delete_forever_outlined,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete permanently?'),
        content: Text(
          '${account.issuer} (${account.label}) and its secret cannot be recovered.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete permanently'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthenticatorMutationBloc>().add(
        AuthenticatorMutationEvent.permanentlyDelete(account.id),
      );
    }
  }
}

class _EmptyTrash extends StatelessWidget {
  const _EmptyTrash();
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.delete_sweep_outlined,
            size: 56,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          const Text(
            'Trash is empty',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Deleted accounts will appear here until you remove them permanently.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}
