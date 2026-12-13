import 'package:authora/ui/core/design/app_empty_state.dart';
import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/domain/models/account_summary.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/trash/bloc/query/trash_query_bloc.dart';
import 'package:authora/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:authora/presentation/trash/bloc/query/trash_query_state.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.lifecycle != current.lifecycle ||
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
            // Deleting or restoring the last account of a tag can change the
            // tag list; Home no longer reacts while this screen is on top.
            context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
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
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              AppGroup(
                children: [
                  for (final account in state.accounts)
                    _TrashRow(account: account),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _TrashRow extends StatelessWidget {
  const _TrashRow({required this.account});
  final AccountSummary account;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return AppTile.navigation(
      icon: LucideIcons.trash2,
      color: scheme.onSurfaceVariant,
      title: account.issuer,
      subtitle: account.label,
      trailingOverride: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.restoreAction,
            onPressed: () => context.read<AuthenticatorMutationBloc>().add(
              AuthenticatorMutationEvent.restore(account.id),
            ),
            icon: Icon(LucideIcons.history, color: scheme.primary),
          ),
          IconButton(
            tooltip: l10n.deletePermanently,
            onPressed: () => _confirmDelete(context),
            icon: Icon(LucideIcons.trash2, color: scheme.error),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deletePermanentlyTitle,
      message: l10n.deletePermanentlyBody(account.issuer, account.label),
      confirmLabel: l10n.deletePermanently,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed && context.mounted) {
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
    return AppEmptyState(
      icon: LucideIcons.trash2,
      title: l10n.trashEmpty,
      message: l10n.trashEmptyBody,
    );
  }
}
