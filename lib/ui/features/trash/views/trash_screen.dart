import 'package:auth_app/core/l10n/l10n_helpers.dart';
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
import 'package:go_router/go_router.dart';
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
          final l10n = context.l10n;
          if (state.status == AuthenticatorMutationStatus.success) {
            context.read<TrashQueryBloc>().add(const TrashQueryEvent.refresh());
            context.read<AuthenticatorQueryBloc>().add(
              const AuthenticatorQueryEvent.refresh(),
            );
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localizeMessage(l10n, state.message)),
              ),
            );
          } else if (state.status == AuthenticatorMutationStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message == null
                      ? l10n.couldNotUpdateTrash
                      : localizeMessage(l10n, state.message),
                ),
              ),
            );
          }
        },
      ),
    ],
    child: Scaffold(
      appBar: AppBar(title: Text(context.l10n.trashTitle)),
      body: BlocBuilder<TrashQueryBloc, TrashQueryState>(
        builder: (context, state) {
          final l10n = context.l10n;
          if (state.status == TrashQueryStatus.loading ||
              state.status == TrashQueryStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.status == TrashQueryStatus.error) {
            return Center(
              child: Text(
                state.errorMessage == null
                    ? l10n.couldNotLoadTrash
                    : localizeMessage(l10n, state.errorMessage),
              ),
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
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
              tooltip: l10n.restoreAction,
              onPressed: () => context.read<AuthenticatorMutationBloc>().add(
                AuthenticatorMutationEvent.restore(account.id),
              ),
              icon: const Icon(Icons.restore_rounded),
            ),
            IconButton(
              tooltip: l10n.deletePermanently,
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
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.deletePermanentlyTitle),
        content: Text(
          dialogContext.l10n.deletePermanentlyBody(
            account.issuer,
            account.label,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => dialogContext.pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(dialogContext.l10n.deletePermanently),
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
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
            Text(
              l10n.trashEmpty,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.trashEmptyBody,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
