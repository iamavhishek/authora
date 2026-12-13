import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_paths.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/opened_transfer_service.dart';
import 'package:authora/domain/models/account_transfer.dart';
import 'package:authora/l10n/app_localizations.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/presentation/transfer/bloc/mutation/transfer_mutation_bloc.dart';
import 'package:authora/presentation/transfer/bloc/mutation/transfer_mutation_event.dart';
import 'package:authora/presentation/transfer/bloc/mutation/transfer_mutation_state.dart';
import 'package:authora/presentation/transfer/bloc/query/transfer_query_bloc.dart';
import 'package:authora/presentation/transfer/bloc/query/transfer_query_event.dart';
import 'package:authora/presentation/transfer/bloc/query/transfer_query_state.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_shell.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:authora/ui/features/transfer/views/transfer_format_tile.dart';
import 'package:authora/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
    appNavigationVisible.value = true;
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
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.transferExport,
      message: l10n.transferWarning,
      confirmLabel: l10n.transferSave,
      cancelLabel: l10n.transferCancel,
    );
    if (confirmed && context.mounted && !bloc.isClosed) {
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
      context: context,
      builder: (_) => TransferPasswordDialog(
        creating: creating,
        vault: vault,
        verifyPassword: vault
            ? context.read<SecurityRepository>().verifyVaultPassword
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<TransferQueryBloc, TransferQueryState>(
          listener: (_, state) {
            _openPending();
            // The import review is a sub-step: hide the tab bar while it shows.
            appNavigationVisible.value =
                state.status != TransferQueryStatus.loaded;
          },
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
              // This tab keeps its state while Home is shown: drop the staged
              // review so it cannot be confirmed (or shown) a second time.
              context.read<TransferQueryBloc>().add(
                const TransferQueryEvent.clear(),
              );
              context.read<TransferMutationBloc>().add(
                const TransferMutationEvent.reset(),
              );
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
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      16,
                                      16,
                                      8,
                                    ),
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
                                      16,
                                      0,
                                      16,
                                      24,
                                    ),
                                    sliver: SliverToBoxAdapter(
                                      child: AppGroup(
                                        children: [
                                          for (final account
                                              in queryState.preview)
                                            AppTile.value(
                                              title: account.issuer,
                                              subtitle: account.label,
                                              trailingValue: account.kind
                                                  .toUpperCase(),
                                            ),
                                        ],
                                      ),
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
                            l10n.transferSubtitle,
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpace.xl),
                          AppSectionHeader(l10n.transferExportSection),
                          _RecommendedExportCard(
                            title: l10n.encryptedTransferTitle,
                            hint: l10n.encryptedTransferHint,
                            badge: l10n.recommendedBackup,
                            action: l10n.transferExport,
                            onExport: busy
                                ? null
                                : () => _export(
                                    context,
                                    TransferFormat.authora,
                                  ),
                          ),
                          const SizedBox(height: AppSpace.xl),
                          AppSectionHeader(l10n.otherExportFormats),
                          AppGroup(
                            children: [
                              TransferFormatTile(
                                icon: LucideIcons.braces,
                                title: l10n.transferJson,
                                subtitle: l10n.transferJsonHint,
                                onTap: busy
                                    ? null
                                    : () =>
                                          _export(context, TransferFormat.json),
                              ),
                              TransferFormatTile(
                                icon: LucideIcons.database,
                                title: l10n.transferSql,
                                subtitle: l10n.transferSqlHint,
                                onTap: busy
                                    ? null
                                    : () =>
                                          _export(context, TransferFormat.sql),
                              ),
                              TransferFormatTile(
                                icon: LucideIcons.fileText,
                                title: l10n.transferText,
                                subtitle: l10n.transferTextHint,
                                onTap: busy
                                    ? null
                                    : () =>
                                          _export(context, TransferFormat.txt),
                              ),
                              TransferFormatTile(
                                icon: LucideIcons.qrCode,
                                title: l10n.transferHtml,
                                subtitle: l10n.transferHtmlHint,
                                onTap: busy
                                    ? null
                                    : () =>
                                          _export(context, TransferFormat.html),
                              ),
                            ],
                          ),
                          const SizedBox(height: Space.s2),
                          AppBanner(message: l10n.readableExportHint),
                          const SizedBox(height: AppSpace.xl),
                          AppSectionHeader(l10n.transferImportSection),
                          AppGroup(
                            children: [
                              AppTile.navigation(
                                icon: LucideIcons.folderOpen,
                                title: l10n.transferChooseFile,
                                subtitle: l10n.transferImportHint,
                                onTap: busy
                                    ? null
                                    : () =>
                                          context.read<TransferQueryBloc>().add(
                                            TransferQueryEvent.preview(
                                              requestPassword: () =>
                                                  _password(context, false),
                                            ),
                                          ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpace.xl),
                          AppSectionHeader(l10n.transferDemo),
                          const SizedBox(height: AppSpace.sm),
                          Text(l10n.transferDemoHint),
                          const SizedBox(height: AppSpace.md),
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
    final message = fallback ?? state.message;
    final notesTooLong = RegExp(
      r'^Notes for account (.*) \((.*)\) are too long\. Notes can be at '
      r'most 10,000 characters\.$',
    ).firstMatch(message ?? '');
    if (notesTooLong != null) {
      return l10n.transferNotesTooLong(
        notesTooLong.group(1)!,
        notesTooLong.group(2)!,
      );
    }
    return switch (message) {
      'Export saved. Keep this file private.' => l10n.transferSaved,
      'Demo saved. Replace the example data before importing.' =>
        l10n.transferDemoSaved,
      'Authentication is required. Try again to continue.' =>
        l10n.transferAuthRequired,
      'Use a valid Authora .authora, JSON or SQL export (version 1).' =>
        l10n.transferInvalid,
      'Import files must be smaller than 5 MB.' => l10n.transferTooLarge,
      'There are no accounts to export.' => l10n.transferNoAccounts,
      'A backup can hold at most 1,000 accounts.' =>
        l10n.transferTooManyAccounts,
      'An account ID is too long to export.' => l10n.transferAccountIdTooLong,
      'The backup is too large. Keep it under 5 MB.' =>
        l10n.transferExportTooLarge,
      'Notes can be at most 10,000 characters.' => l10n.notesTooLong,
      'Incorrect vault password.' => l10n.vaultPasswordIncorrect,
      'Incorrect password or damaged .authora file.' =>
        l10n.transferWrongFilePassword,
      _ => l10n.transferFailed,
    };
  }
}

/// Promoted backup option: brand-outlined card with its own export action.
class _RecommendedExportCard extends StatelessWidget {
  const _RecommendedExportCard({
    required this.title,
    required this.hint,
    required this.badge,
    required this.action,
    required this.onExport,
  });

  final String title;
  final String hint;
  final String badge;
  final String action;
  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Material(
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: scheme.primary, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onExport,
        child: Padding(
          padding: const EdgeInsets.all(Space.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.s1,
            children: [
              Row(
                spacing: Space.s2,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: SizedBox.square(
                      dimension: Sizes.controlMd,
                      child: Icon(
                        LucideIcons.lockKeyhole,
                        color: scheme.onPrimary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(title, style: context.text.titleMedium),
                  ),
                ],
              ),
              Text(
                badge,
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.success,
                ),
              ),
              Text(
                hint,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              FilledButton.icon(
                onPressed: onExport,
                icon: const Icon(LucideIcons.download),
                label: Text(action),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
