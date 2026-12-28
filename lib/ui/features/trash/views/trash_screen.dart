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
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/core/design/app_page.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/app_message.dart';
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
            ScaffoldMessenger.of(context)
                .showMessage(localizeMessage(l10n, state.message));
          } else if (state.status == AuthenticatorMutationStatus.failure) {
            ScaffoldMessenger.of(context).showMessage(
              state.message == null
                  ? l10n.couldNotUpdateTrash
                  : localizeMessage(l10n, state.message),
            );
          }
        },
      ),
    ],
    child: AppPage(
      title: context.l10n.trashTitle,
      child: BlocBuilder<TrashQueryBloc, TrashQueryState>(
        builder: (context, state) {
          final l10n = context.l10n;
          if (state.status == TrashQueryStatus.loading ||
              state.status == TrashQueryStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.status == TrashQueryStatus.error) {
            return AppEmptyState(
              icon: LucideIcons.circleAlert,
              title: l10n.trashTitle,
              message: state.errorMessage == null
                  ? l10n.couldNotLoadTrash
                  : localizeMessage(l10n, state.errorMessage),
              action: OutlinedButton(
                onPressed: () => context.read<TrashQueryBloc>().add(
                  const TrashQueryEvent.load(),
                ),
                child: Text(l10n.retry),
              ),
            );
          } else if (state.accounts.isEmpty) {
            return const _EmptyTrash();
          }
          return AppPageList(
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
    return AppTile.navigation(
      // The account's own icon: people look for what they deleted.
      leading: ConfiguredAccountServiceIcon(issuer: account.issuer),
      title: account.issuer,
      subtitle: account.label,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(
            onPressed: () => context.read<AuthenticatorMutationBloc>().add(
              AuthenticatorMutationEvent.restore(account.id),
            ),
            child: Text(l10n.restoreAction),
          ),
          IconButton(
            tooltip: l10n.deletePermanently,
            onPressed: () => _confirmDelete(context),
            icon: const Icon(LucideIcons.trash2),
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
