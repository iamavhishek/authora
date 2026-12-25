import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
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
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_shell.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_page.dart';
import 'package:authora/ui/core/design/app_section.dart';
import 'package:authora/ui/core/design/app_empty_state.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/features/transfer/views/transfer_format_tile.dart';
import 'package:authora/ui/features/transfer/views/transfer_password_dialog.dart';
import 'package:authora/ui/core/design/app_message.dart';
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
    return showAdaptivePopup<String>(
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
              ScaffoldMessenger.of(context).showMessage(_message(l10n, state));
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
              context.goNamed(RouteNames.home);
            }
          },
        ),
      ],
      child: BlocBuilder<TransferQueryBloc, TransferQueryState>(
        builder: (context, query) =>
            BlocBuilder<TransferMutationBloc, TransferMutationState>(
              builder: (context, mutation) {
                final busy =
                    query.status == TransferQueryStatus.loading ||
                    mutation.status == TransferMutationStatus.inProgress;
                return query.status == TransferQueryStatus.loaded
                    ? _review(context, query, busy: busy)
                    : _overview(context, query, mutation, busy: busy);
              },
            ),
      ),
    );
  }

  /// The file's accounts, checked by the person before anything is saved.
  Widget _review(
    BuildContext context,
    TransferQueryState query, {
    required bool busy,
  }) {
    final l10n = context.l10n;
    // Back cancels the review, like the Cancel button.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) _cancel(context);
      },
      child: AppPage(
        title: l10n.transferReview,
        bottomAction: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: Space.s2),
            ],
            Row(
              spacing: Space.s2,
              children: [
                TextButton(
                  onPressed: busy ? null : () => _cancel(context),
                  child: Text(l10n.transferCancel),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: busy || query.preview.isEmpty
                        ? null
                        : () => context.read<TransferMutationBloc>().add(
                            const TransferMutationEvent.confirmImport(),
                          ),
                    child: Text(l10n.transferConfirm),
                  ),
                ),
              ],
            ),
          ],
        ),
        child: query.preview.isEmpty
            ? AppEmptyState(
                icon: LucideIcons.fileSearch,
                title: l10n.transferReview,
                message: l10n.transferEmpty,
              )
            : AppPageList(
                children: [
                  Text(
                    l10n.transferReviewHint,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                  AppGroup(
                    children: [
                      for (final account in query.preview)
                        AppTile.value(
                          title: account.issuer,
                          subtitle: account.label,
                          trailingValue: account.kind.toUpperCase(),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  /// Ordered by how good the choice is: the safe backup first, then restoring
  /// one, then formats anyone can read, then sample files.
  Widget _overview(
    BuildContext context,
    TransferQueryState query,
    TransferMutationState mutation, {
    required bool busy,
  }) {
    final l10n = context.l10n;
    final message = mutation.message ?? query.errorMessage;
    final failed =
        mutation.status == TransferMutationStatus.failure ||
        query.status == TransferQueryStatus.error;
    VoidCallback? export(TransferFormat format) =>
        busy ? null : () => _export(context, format);
    VoidCallback? sample(TransferFormat format) => busy
        ? null
        : () => context.read<TransferMutationBloc>().add(
            TransferMutationEvent.export(format, demo: true),
          );
    return AppPage(
      title: l10n.navBackup,
      child: AppPageList(
        children: [
          if (busy)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.s1,
              children: [
                const LinearProgressIndicator(),
                Text(l10n.transferBusy),
              ],
            ),
          if (message != null)
            Semantics(
              liveRegion: true,
              child: AppBanner(
                tone: failed ? AppBannerTone.danger : AppBannerTone.info,
                message: _message(l10n, mutation, fallback: message),
              ),
            ),
          _EncryptedBackupCard(onExport: export(TransferFormat.authora)),
          AppSection(
            title: l10n.transferImportSection,
            children: [
              AppTile.navigation(
                icon: LucideIcons.folderOpen,
                title: l10n.transferChooseFile,
                subtitle: l10n.transferImportHint,
                enabled: !busy,
                onTap: () => context.read<TransferQueryBloc>().add(
                  TransferQueryEvent.preview(
                    requestPassword: () => _password(context, false),
                  ),
                ),
              ),
            ],
          ),
          AppSection(
            title: l10n.otherExportFormats,
            notice: Padding(
              padding: const EdgeInsets.only(bottom: Space.s1),
              child: AppBanner(message: l10n.readableExportHint),
            ),
            children: [
              TransferFormatTile(
                icon: LucideIcons.braces,
                title: l10n.transferJson,
                subtitle: l10n.transferJsonHint,
                onTap: export(TransferFormat.json),
              ),
              TransferFormatTile(
                icon: LucideIcons.database,
                title: l10n.transferSql,
                subtitle: l10n.transferSqlHint,
                onTap: export(TransferFormat.sql),
              ),
              TransferFormatTile(
                icon: LucideIcons.fileText,
                title: l10n.transferText,
                subtitle: l10n.transferTextHint,
                onTap: export(TransferFormat.txt),
              ),
              TransferFormatTile(
                icon: LucideIcons.qrCode,
                title: l10n.transferHtml,
                subtitle: l10n.transferHtmlHint,
                onTap: export(TransferFormat.html),
              ),
            ],
          ),
          AppSection(
            title: l10n.transferDemo,
            footer: l10n.transferDemoHint,
            children: [
              AppTile.action(
                icon: LucideIcons.download,
                title: l10n.transferDemoJson,
                enabled: !busy,
                onTap: sample(TransferFormat.json),
              ),
              AppTile.action(
                icon: LucideIcons.download,
                title: l10n.transferDemoSql,
                enabled: !busy,
                onTap: sample(TransferFormat.sql),
              ),
            ],
          ),
        ],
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

/// The one backup most people should make. It carries the page's only filled
/// button, so it reads as the default without a "recommended" sticker.
class _EncryptedBackupCard extends StatelessWidget {
  const _EncryptedBackupCard({required this.onExport});

  final VoidCallback? onExport;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.s2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.encryptedTransferTitle, style: context.text.titleMedium),
            const SizedBox(height: Space.s1 / 2),
            Text(
              l10n.encryptedTransferHint,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: Space.s2),
            FilledButton.icon(
              onPressed: onExport,
              icon: const Icon(LucideIcons.lockKeyhole),
              label: Text(l10n.transferExport),
            ),
          ],
        ),
      ),
    );
  }
}
