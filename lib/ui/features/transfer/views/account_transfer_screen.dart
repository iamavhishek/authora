import 'package:auth_app/core/router/route_paths.dart';
import 'package:auth_app/data/services/opened_transfer_service.dart';
import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/core/security/native_interaction_tracker.dart';
import 'package:auth_app/domain/models/account_transfer.dart';
import 'package:auth_app/l10n/app_localizations.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:auth_app/presentation/auth/bloc/auth_state.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_bloc.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_event.dart';
import 'package:auth_app/presentation/transfer/bloc/mutation/transfer_mutation_state.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_bloc.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_event.dart';
import 'package:auth_app/presentation/transfer/bloc/query/transfer_query_state.dart';
import 'package:auth_app/ui/features/transfer/views/transfer_format_tile.dart';
import 'package:flutter/material.dart';
import 'package:auth_app/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AccountTransferScreen extends StatefulWidget {
  const AccountTransferScreen({super.key});

  @override
  State<AccountTransferScreen> createState() => _AccountTransferScreenState();
}

class _AccountTransferScreenState extends State<AccountTransferScreen> {
  late final OpenedTransferService openedFiles;
  bool _opening = false;
  @override
  void initState() {
    super.initState();
    openedFiles = context.read<OpenedTransferService>()
      ..addListener(_openPending);
    _openPending();
  }

  void _openPending() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!openedFiles.hasPending) {
        _opening = false;
        return;
      }
      if (_opening) return;
      final security = context.read<AuthBloc>().state;
      if (!security.secretsAccessible || security.isLocked) return;
      if (context.read<TransferQueryBloc>().state.status ==
              TransferQueryStatus.loading ||
          context.read<TransferMutationBloc>().state.status ==
              TransferMutationStatus.inProgress) {
        return;
      }
      _opening = true;
      context.read<TransferMutationBloc>().add(
        const TransferMutationEvent.reset(),
      );
      context.read<TransferQueryBloc>().add(
        TransferQueryEvent.preview(
          requestPassword: () => _password(context, false),
        ),
      );
    });
  }

  @override
  void dispose() {
    openedFiles.removeListener(_openPending);
    super.dispose();
  }

  void _cancel(BuildContext context) {
    context.read<TransferQueryBloc>().add(const TransferQueryEvent.clear());
    context.read<TransferMutationBloc>().add(
      const TransferMutationEvent.reset(),
    );
  }

  Future<void> _export(BuildContext context, TransferFormat format) async {
    final bloc = context.read<TransferMutationBloc>();
    final l10n = context.l10n;
    if (format == TransferFormat.authora) {
      bloc.add(
        TransferMutationEvent.export(
          format,
          requestPassword: () => _password(context, false, vault: true),
        ),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.transferExport),
        content: Text(l10n.transferWarning),
        actions: [
          TextButton(
            onPressed: () => context.pop(false),
            child: Text(l10n.transferCancel),
          ),
          FilledButton(
            onPressed: () => context.pop(true),
            child: Text(l10n.transferSave),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted && !bloc.isClosed) {
      bloc.add(TransferMutationEvent.export(format));
    }
  }

  Future<String?> _password(
    BuildContext context,
    bool creating, {
    bool vault = false,
  }) async {
    if (!context.mounted) return null;
    return showDialog<String>(
      useRootNavigator: false,
      context: context,
      builder: (_) => TransferPasswordDialog(creating: creating, vault: vault),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<TransferQueryBloc, TransferQueryState>(
          listener: (_, _) => _openPending(),
        ),
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            _openPending();
            final tracker = context.read<NativeInteractionTracker>();
            if (state.isLocked ||
                (!state.secretsAccessible && !tracker.isActive)) {
              _cancel(context);
            }
          },
        ),
        BlocListener<TransferMutationBloc, TransferMutationState>(
          listener: (context, state) {
            _openPending();
            if (state.message != null) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(_message(l10n, state))));
            }
            if (state.didImport) {
              context.read<AuthenticatorQueryBloc>().add(
                const AuthenticatorQueryEvent.refresh(),
              );
              context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
              context.go(RoutePaths.home);
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.transferTitle)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: BlocBuilder<TransferQueryBloc, TransferQueryState>(
                builder: (context, queryState) {
                  return BlocBuilder<
                    TransferMutationBloc,
                    TransferMutationState
                  >(
                    builder: (context, mutationState) {
                      final busy =
                          queryState.status == TransferQueryStatus.loading ||
                          mutationState.status ==
                              TransferMutationStatus.inProgress;
                      if (queryState.status == TransferQueryStatus.loaded) {
                        return Column(
                          children: [
                            Expanded(
                              child: CustomScrollView(
                                slivers: [
                                  SliverPadding(
                                    padding: const EdgeInsets.all(24),
                                    sliver: SliverToBoxAdapter(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.transferReview,
                                            style: Theme.of(context)
                                                .textTheme
                                                .headlineSmall,
                                          ),
                                          const SizedBox(height: 12),
                                          Text(l10n.transferReviewHint),
                                          if (queryState.preview.isEmpty) ...[
                                            const SizedBox(height: 16),
                                            Text(l10n.transferEmpty),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                  SliverPadding(
                                    padding: const EdgeInsets.fromLTRB(
                                      24,
                                      0,
                                      24,
                                      24,
                                    ),
                                    sliver: SliverList.separated(
                                      itemCount: queryState.preview.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(height: 12),
                                      itemBuilder: (context, index) {
                                        final account =
                                            queryState.preview[index];
                                        return Card(
                                          margin: EdgeInsets.zero,
                                          child: ListTile(
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 20,
                                                  vertical: 12,
                                                ),
                                            title: Text(account.issuer),
                                            subtitle: Text(account.label),
                                            trailing: Text(
                                              account.kind.toUpperCase(),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .scaffoldBackgroundColor,
                                border: Border(
                                  top: BorderSide(
                                    color: Theme.of(context).dividerColor,
                                  ),
                                ),
                              ),
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (busy) ...[
                                    const LinearProgressIndicator(),
                                    const SizedBox(height: 16),
                                  ],
                                  Row(
                                    children: [
                                      TextButton(
                                        onPressed: busy
                                            ? null
                                            : () => _cancel(context),
                                        child: Text(l10n.transferCancel),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: FilledButton.icon(
                                          onPressed:
                                              busy || queryState.preview.isEmpty
                                              ? null
                                              : () => context
                                                    .read<
                                                      TransferMutationBloc
                                                    >()
                                                    .add(
                                                      const TransferMutationEvent.confirmImport(),
                                                    ),
                                          icon: const Icon(
                                            LucideIcons.check,
                                          ),
                                          label: Text(l10n.transferConfirm),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }
                      final message =
                          mutationState.message ?? queryState.errorMessage;
                      return ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          if (busy) ...[
                            const LinearProgressIndicator(),
                            const SizedBox(height: 12),
                            Text(l10n.transferBusy),
                            const SizedBox(height: 20),
                          ],
                          if (message != null) ...[
                            Semantics(
                              liveRegion: true,
                              child: Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Text(
                                    _message(
                                      l10n,
                                      mutationState,
                                      fallback: message,
                                    ),
                                    style: TextStyle(
                                      color:
                                          mutationState.status ==
                                                  TransferMutationStatus
                                                      .failure ||
                                              queryState.status ==
                                                  TransferQueryStatus.error
                                          ? Theme.of(
                                              context,
                                            ).colorScheme.error
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                          Text(
                            l10n.transferExport,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.transferSubtitle,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Card(
                            color: Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    16,
                                    16,
                                    16,
                                    0,
                                  ),
                                  child: Text(
                                    l10n.recommendedBackup,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimaryContainer,
                                        ),
                                  ),
                                ),
                                TransferFormatTile(
                                  icon: LucideIcons.lockKeyhole,
                                  title: l10n.encryptedTransferTitle,
                                  subtitle: l10n.encryptedTransferHint,
                                  onTap: busy
                                      ? null
                                      : () => _export(
                                          context,
                                          TransferFormat.authora,
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            l10n.transferImport,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.transferImportHint),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: busy
                                ? null
                                : () => context.read<TransferQueryBloc>().add(
                                    TransferQueryEvent.preview(
                                      requestPassword: () =>
                                          _password(context, false),
                                    ),
                                  ),
                            icon: const Icon(LucideIcons.folderOpen),
                            label: Text(l10n.transferChooseFile),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            l10n.otherExportFormats,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            l10n.readableExportHint,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            child: Column(
                              children: [
                                TransferFormatTile(
                                  icon: LucideIcons.braces,
                                  title: l10n.transferJson,
                                  subtitle: l10n.transferJsonHint,
                                  onTap: busy
                                      ? null
                                      : () => _export(
                                          context,
                                          TransferFormat.json,
                                        ),
                                ),
                                const Divider(height: 1, indent: 76),
                                TransferFormatTile(
                                  icon: LucideIcons.database,
                                  title: l10n.transferSql,
                                  subtitle: l10n.transferSqlHint,
                                  onTap: busy
                                      ? null
                                      : () => _export(
                                          context,
                                          TransferFormat.sql,
                                        ),
                                ),
                                const Divider(height: 1, indent: 76),
                                TransferFormatTile(
                                  icon: LucideIcons.fileText,
                                  title: l10n.transferText,
                                  subtitle: l10n.transferTextHint,
                                  onTap: busy
                                      ? null
                                      : () => _export(
                                          context,
                                          TransferFormat.txt,
                                        ),
                                ),
                                const Divider(height: 1, indent: 76),
                                TransferFormatTile(
                                  icon: LucideIcons.qrCode,
                                  title: l10n.transferHtml,
                                  subtitle: l10n.transferHtmlHint,
                                  onTap: busy
                                      ? null
                                      : () => _export(
                                          context,
                                          TransferFormat.html,
                                        ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            l10n.transferDemo,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(l10n.transferDemoHint),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => context
                                          .read<TransferMutationBloc>()
                                          .add(
                                            const TransferMutationEvent.export(
                                              TransferFormat.json,
                                              demo: true,
                                            ),
                                          ),
                                icon: const Icon(LucideIcons.download),
                                label: Text(l10n.transferDemoJson),
                              ),
                              OutlinedButton.icon(
                                onPressed: busy
                                    ? null
                                    : () => context
                                          .read<TransferMutationBloc>()
                                          .add(
                                            const TransferMutationEvent.export(
                                              TransferFormat.sql,
                                              demo: true,
                                            ),
                                          ),
                                icon: const Icon(LucideIcons.download),
                                label: Text(l10n.transferDemoSql),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _message(
    AppLocalizations l10n,
    TransferMutationState state, {
    String? fallback,
  }) {
    if (state.didImport) {
      return l10n.transferImported(state.added, state.skipped);
    }
    return switch (fallback ?? state.message) {
      'Export saved. Keep this file private.' => l10n.transferSaved,
      'Demo saved. Replace the example data before importing.' =>
        l10n.transferDemoSaved,
      'Authentication is required. Try again to continue.' =>
        l10n.transferAuthRequired,
      'Use a valid Authora .authora, JSON or SQL export (version 1).' =>
        l10n.transferInvalid,
      'Import files must be smaller than 5 MB.' => l10n.transferTooLarge,
      'There are no accounts to export.' => l10n.transferNoAccounts,
      _ => l10n.transferFailed,
    };
  }
}
