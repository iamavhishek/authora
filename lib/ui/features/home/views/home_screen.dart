import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/temporary_file_cleanup.dart';
import 'package:authora/domain/models/generated_code.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_state.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:authora/ui/core/adaptive_card_collection.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/authora_logo.dart';
import 'package:authora/ui/core/bridged_reactive_form.dart';
import 'package:authora/ui/core/tag_pill.dart';
import 'package:authora/ui/features/add_account/views/add_account_menu.dart';
import 'package:authora/ui/features/home/views/account_code_card.dart';
import 'package:authora/ui/features/home/views/account_details_sheet.dart';
import 'package:authora/ui/features/home/views/trash_confirmation.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart'
    as legacy
    show InputDecoration, OutlineInputBorder;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:reactive_forms/reactive_forms.dart';

class _HomeTagFilters extends StatelessWidget {
  const _HomeTagFilters({super.key, required this.selected});
  final String? selected;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TagQueryBloc, TagQueryState>(
        builder: (context, state) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              TagPill(
                key: const ValueKey('all-tag-filter'),
                minHeight: 36,
                label: context.l10n.allTags,
                compact: true,
                selected: selected == null,
                onTap: () => context.read<AuthenticatorQueryBloc>().add(
                  const AuthenticatorQueryEvent.filterTag(null),
                ),
              ),
              for (final tag in state.tags) ...[
                const SizedBox(width: 8),
                TagPill(
                  key: ValueKey('tag-filter-$tag'),
                  minHeight: 36,
                  label: tag,
                  compact: true,
                  selected: selected?.toLowerCase() == tag.toLowerCase(),
                  onTap: () => context.read<AuthenticatorQueryBloc>().add(
                    AuthenticatorQueryEvent.filterTag(tag),
                  ),
                ),
              ],
              if (state.status == TagQueryStatus.error)
                IconButton(
                  tooltip: context.l10n.tagsLoadFailed,
                  onPressed: () => context.read<TagQueryBloc>().add(
                    const TagQueryEvent.refresh(),
                  ),
                  icon: const Icon(LucideIcons.refreshCw),
                ),
            ],
          ),
        ),
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _addMenuOpen = false;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<AuthenticatorQueryBloc>().add(
      const AuthenticatorQueryEvent.search(''),
    );
  }

  void _clearFilters() {
    _clearSearch();
    _searchFocus.unfocus();
    context.read<AuthenticatorQueryBloc>().add(
      const AuthenticatorQueryEvent.filterTag(null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hideCodes = context.select(
      (SecurityQueryBloc bloc) => bloc.state.hideCodes,
    );
    final showNextCode = context.select(
      (SecurityQueryBloc bloc) => bloc.state.showNextCode,
    );
    final tapToCopyEnabled = context.select(
      (SecurityQueryBloc bloc) => bloc.state.tapToCopyEnabled,
    );
    final showAccountName = context.select(
      (SecurityQueryBloc bloc) => bloc.state.showAccountName,
    );
    final gridView = context.select(
      (SecurityQueryBloc bloc) => bloc.state.gridViewEnabled,
    );
    return BlocListener<SecurityMutationBloc, SecurityMutationState>(
      listener: (context, mutation) {
        // Silent preference saves need a refresh; clipboard operations do not.
        if (mutation.status == SecurityMutationStatus.success &&
            mutation.message == null) {
          context.read<SecurityQueryBloc>().add(
            const SecurityQueryEvent.load(),
          );
        }
      },
      child: BlocListener<TagMutationBloc, TagMutationState>(
        listener: (context, mutation) {
          if (mutation.status == TagMutationStatus.success &&
              mutation.accountId != null) {
            context.read<AuthenticatorQueryBloc>().add(
              const AuthenticatorQueryEvent.refresh(),
            );
            context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
          }
        },
        child: BlocListener<AuthenticatorMutationBloc, AuthenticatorMutationState>(
          listener: (context, mutation) {
            final l10n = context.l10n;
            if (mutation.status == AuthenticatorMutationStatus.success) {
              context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
              final hotpCode = mutation.hotpCode;
              if (hotpCode != null) {
                // Consume the one-shot HOTP result into display state.
                context.read<AuthenticatorQueryBloc>().add(
                  AuthenticatorQueryEvent.hotpRevealed(hotpCode),
                );
              } else {
                context.read<AuthenticatorQueryBloc>().add(
                  const AuthenticatorQueryEvent.refresh(),
                );
              }
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizeMessage(l10n, mutation.message)),
                ),
              );
            } else if (mutation.status == AuthenticatorMutationStatus.failure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    mutation.message == null
                        ? l10n.couldNotUpdateAccount
                        : localizeMessage(l10n, mutation.message),
                  ),
                ),
              );
            }
          },
          child: BlocBuilder<AuthenticatorQueryBloc, AuthenticatorQueryState>(
            builder: (context, state) {
              final l10n = context.l10n;
              return Scaffold(
                appBar: AppBar(
                  title: Row(
                    children: [
                      const AuthoraLogo(),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          l10n.appTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    if (MediaQuery.sizeOf(context).width >= 600)
                      IconButton(
                        key: const ValueKey('toggle-card-layout'),
                        tooltip: gridView
                            ? l10n.showListView
                            : l10n.showGridView,
                        onPressed: () =>
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setGridView(
                                !gridView,
                              ),
                            ),
                        icon: Icon(
                          gridView ? LucideIcons.list : LucideIcons.layoutGrid,
                        ),
                      ),
                    IconButton(
                      tooltip: l10n.sortAccounts,
                      onPressed: () => _showSort(context),
                      icon: const Icon(LucideIcons.listFilter),
                    ),
                    IconButton(
                      tooltip: l10n.settingsTooltip,
                      onPressed: () => context.pushNamed(RouteNames.settings),
                      icon: const Icon(LucideIcons.settings),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                body: SafeArea(
                  top: false,
                  bottom: false,
                  child:
                      state.status == AuthenticatorQueryStatus.loading ||
                          state.status == AuthenticatorQueryStatus.initial
                      ? const Center(child: CircularProgressIndicator())
                      : Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1040),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextField(
                                    key: const ValueKey('home-search'),
                                    controller: _searchController,
                                    focusNode: _searchFocus,
                                    onTapOutside: (_) => _searchFocus.unfocus(),
                                    textInputAction: TextInputAction.search,
                                    onChanged: (value) => context
                                        .read<AuthenticatorQueryBloc>()
                                        .add(
                                          AuthenticatorQueryEvent.search(value),
                                        ),
                                    decoration: InputDecoration(
                                      hintText: l10n.searchAccounts,
                                      prefixIcon: const Icon(
                                        LucideIcons.search,
                                        size: 20,
                                      ),
                                      suffixIcon: state.query.isEmpty
                                          ? null
                                          : IconButton(
                                              key: const ValueKey(
                                                'clear-search',
                                              ),
                                              tooltip: l10n.clearSearch,
                                              onPressed: _clearSearch,
                                              icon: const Icon(
                                                LucideIcons.x,
                                                size: 20,
                                              ),
                                            ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _HomeTagFilters(
                                    key: const ValueKey('home-tags'),
                                    selected: state.selectedTag,
                                  ),
                                  const SizedBox(height: 16),
                                  Expanded(
                                    child:
                                        state.status ==
                                            AuthenticatorQueryStatus.error
                                        ? _HomeStatePanel(
                                            icon: LucideIcons.circleAlert,
                                            title: l10n.accountsLoadFailed,
                                            body: l10n.accountsLoadFailedHint,
                                            action: l10n.retry,
                                            onAction: () => context
                                                .read<AuthenticatorQueryBloc>()
                                                .add(
                                                  const AuthenticatorQueryEvent.load(),
                                                ),
                                          )
                                        : state.codes.isEmpty
                                        ? state.selectedTag != null ||
                                                  state.query.isNotEmpty
                                              ? _HomeStatePanel(
                                                  icon: LucideIcons.search,
                                                  title:
                                                      l10n.noMatchingAccounts,
                                                  body: l10n
                                                      .noMatchingAccountsHint,
                                                  action: l10n.clearFilters,
                                                  onAction: _clearFilters,
                                                )
                                              : const _EmptyState()
                                        : AdaptiveCardCollection(
                                            padding: EdgeInsets.only(
                                              bottom:
                                                  96 +
                                                  MediaQuery.paddingOf(context)
                                                      .bottom,
                                            ),
                                            grid: gridView,
                                            itemCount: state.codes.length,
                                            itemBuilder: (context, index) =>
                                                AccountCodeCard(
                                                  key: ValueKey(
                                                    state
                                                        .codes[index]
                                                        .accountId,
                                                  ),
                                                  item: state.codes[index],
                                                  hideCode: hideCodes,
                                                  showNextCode: showNextCode,
                                                  tapToCopyEnabled:
                                                      tapToCopyEnabled,
                                                  showAccountName:
                                                      showAccountName,
                                                  onLongPress: () =>
                                                      _CardActions(
                                                        item:
                                                            state.codes[index],
                                                      ).show(context),
                                                ),
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
                floatingActionButton: FloatingActionButton.extended(
                  onPressed: () => _showAddMenu(context),
                  icon: Icon(
                    _addMenuOpen ? LucideIcons.x : LucideIcons.plus,
                  ),
                  label: Text(
                    _addMenuOpen ? l10n.closeAction : l10n.addAccount,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showAddMenu(BuildContext context) async {
    if (_addMenuOpen) return;
    setState(() => _addMenuOpen = true);
    final action = await showDialog<AddAccountMethod>(
      useRootNavigator: false,
      context: context,
      barrierColor: Colors.black.withValues(alpha: .7),
      builder: (_) => const AddAccountMenu(),
    );
    if (!mounted) return;
    setState(() => _addMenuOpen = false);
    if (action == null || !context.mounted) return;
    if (action == AddAccountMethod.gallery) {
      final image = await context.read<NativeInteractionTracker>().run(
        () => ImagePicker().pickImage(source: ImageSource.gallery),
      );
      if (image == null) return;
      if (!context.mounted) {
        await deleteTemporaryPickedImage(image.path);
        return;
      }
      _showAdd(context, 'gallery', imagePath: image.path);
      return;
    }
    _showAdd(context, switch (action) {
      AddAccountMethod.gallery => 'gallery',
      AddAccountMethod.manual => 'manual',
      AddAccountMethod.scan => 'scan',
    });
  }

  void _showAdd(BuildContext context, String mode, {String? imagePath}) {
    context.read<AuthenticatorMutationBloc>().add(
      const AuthenticatorMutationEvent.reset(),
    );
    context.pushNamed(
      RouteNames.addAccount,
      queryParameters: {'mode': mode},
      extra: imagePath,
    );
  }

  void _showSort(BuildContext context) {
    String? pendingSort;
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) =>
          BlocConsumer<SecurityMutationBloc, SecurityMutationState>(
            bloc: context.read<SecurityMutationBloc>(),
            listener: (sheetContext, state) {
              if (pendingSort == null) return;
              if (state.status == SecurityMutationStatus.success) {
                context.read<AuthenticatorQueryBloc>().add(
                  AuthenticatorQueryEvent.setSort(pendingSort!),
                );
                context.read<SecurityQueryBloc>().add(
                  const SecurityQueryEvent.refresh(),
                );
                sheetContext.pop();
              } else if (state.status == SecurityMutationStatus.failure) {
                pendingSort = null;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      localizeMessage(
                        l10n,
                        state.message ?? 'Could not save settings.',
                      ),
                    ),
                  ),
                );
              }
            },
            builder: (sheetContext, mutation) {
              final selected = context
                  .read<SecurityQueryBloc>()
                  .state
                  .accountSort;
              final busy = mutation.status == SecurityMutationStatus.inProgress;
              return SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                        child: Text(
                          l10n.sortAccounts,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      for (final option in <String, String>{
                        'nameAsc': l10n.sortNameAsc,
                        'nameDesc': l10n.sortNameDesc,
                        'newest': l10n.sortNewest,
                        'oldest': l10n.sortOldest,
                      }.entries)
                        ListTile(
                          title: Text(option.value),
                          selected: selected == option.key,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          trailing: selected == option.key
                              ? Icon(
                                  LucideIcons.check,
                                  color: Theme.of(context).colorScheme.primary,
                                )
                              : null,
                          enabled: !busy,
                          onTap: () {
                            pendingSort = option.key;
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setAccountSort(option.key),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
    );
  }
}

class _AccountActionTile extends StatelessWidget {
  const _AccountActionTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final destructive = color == theme.colorScheme.error;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 38),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: theme.cardTheme.color,
        foregroundColor: destructive ? color : theme.colorScheme.onSurface,
        side: BorderSide(color: color.withValues(alpha: .25)),
        textStyle: theme.textTheme.labelLarge,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardActions {
  const _CardActions({required this.item});
  final GeneratedCode item;

  Future<void> show(BuildContext context) async {
    final l10n = context.l10n;
    final action = await showAdaptivePopup<String>(
      context: context,
      builder: (sheetContext) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                item.issuer,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            GridView.count(
              crossAxisCount: 2,
              mainAxisExtent: 38,
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                for (final action in [
                  (
                    id: 'edit',
                    label: l10n.editAccount,
                    icon: LucideIcons.pencil,
                  ),
                  (
                    id: 'qr',
                    label: l10n.qrCodeAction,
                    icon: LucideIcons.qrCode,
                  ),
                  (
                    id: 'tag',
                    label: l10n.addTagAction,
                    icon: LucideIcons.tag,
                  ),
                  (
                    id: 'trash',
                    label: l10n.trashTitle,
                    icon: LucideIcons.trash2,
                  ),
                ])
                  _AccountActionTile(
                    label: action.label,
                    icon: action.icon,
                    color: action.id == 'trash'
                        ? Theme.of(sheetContext).colorScheme.error
                        : Theme.of(sheetContext).colorScheme.primary,
                    onTap: () => sheetContext.pop(action.id),
                  ),
              ],
            ),
            if (item.kind == 'hotp')
              ListTile(
                leading: const Icon(LucideIcons.refreshCw),
                title: Text(l10n.resyncCounterAction),
                onTap: () => sheetContext.pop('resync'),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted) return;
    switch (action) {
      case 'edit':
        await showAccountEditor(context, item.accountId);
      case 'qr':
        await showAccountQr(context, item.accountId);
      case 'tag':
        await showAccountEditor(context, item.accountId, tagsOnly: true);
      case 'trash':
        final confirmed = await confirmMoveToTrash(context, item.issuer);
        if (!confirmed || !context.mounted) return;
        context.read<AuthenticatorMutationBloc>().add(
          AuthenticatorMutationEvent.remove(item.accountId),
        );
      case 'resync':
        _showResyncDialog(context);
    }
  }

  void _showResyncDialog(BuildContext context) {
    showDialog<void>(
      useRootNavigator: false,
      context: context,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<AuthenticatorMutationBloc>(),
        child: _CounterResyncDialog(
          accountId: item.accountId,
          currentCounter: item.counter,
        ),
      ),
    );
  }
}

class _CounterResyncDialog extends StatefulWidget {
  const _CounterResyncDialog({
    required this.accountId,
    required this.currentCounter,
  });
  final String accountId;
  final int? currentCounter;

  @override
  State<_CounterResyncDialog> createState() => _CounterResyncDialogState();
}

class _CounterResyncDialogState extends State<_CounterResyncDialog> {
  late final FormGroup form;
  bool _allowBackward = false;

  @override
  void initState() {
    super.initState();
    form = FormGroup({
      'counter': FormControl<String>(
        value: widget.currentCounter == null
            ? ''
            : '${widget.currentCounter! + 1}',
        validators: [
          Validators.required,
          Validators.pattern(r'^\d+$', validationMessage: 'Digits only'),
        ],
      ),
    });
  }

  @override
  void dispose() {
    form.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<AuthenticatorMutationBloc, AuthenticatorMutationState>(
    listener: (context, state) {
      if (state.status == AuthenticatorMutationStatus.success) {
        context.pop();
        context.read<AuthenticatorQueryBloc>().add(
          const AuthenticatorQueryEvent.refresh(),
        );
      }
    },
    child: AlertDialog(
      title: Text(context.l10n.resyncCounterTitle),
      content: BridgedReactiveForm(
        formGroup: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.currentCounter == null
                  ? context.l10n.enterNextCounter
                  : context.l10n.currentCounterEnterHigher(
                      widget.currentCounter!,
                    ),
            ),
            const SizedBox(height: 12),
            ReactiveTextField<String>(
              formControlName: 'counter',
              keyboardType: TextInputType.number,
              decoration: legacy.InputDecoration(
                labelText: context.l10n.counterField,
                border: const legacy.OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Checkbox(
                  value: _allowBackward,
                  onChanged: (value) =>
                      setState(() => _allowBackward = value ?? false),
                ),
                Expanded(
                  child: Text(
                    context.l10n.allowBackward,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(),
          child: Text(context.l10n.cancel),
        ),
        BridgedReactiveForm(
          formGroup: form,
          child: ReactiveFormConsumer(
            builder: (context, formGroup, _) =>
                BlocBuilder<
                  AuthenticatorMutationBloc,
                  AuthenticatorMutationState
                >(
                  builder: (context, state) => FilledButton(
                    onPressed:
                        formGroup.valid &&
                            state.status !=
                                AuthenticatorMutationStatus.inProgress
                        ? () {
                            final raw =
                                formGroup.control('counter').value as String;
                            final counter = int.tryParse(raw.trim());
                            if (counter == null) return;
                            context.read<AuthenticatorMutationBloc>().add(
                              AuthenticatorMutationEvent.updateHotpCounter(
                                id: widget.accountId,
                                counter: counter,
                                allowBackward: _allowBackward,
                              ),
                            );
                          }
                        : null,
                    child: Text(context.l10n.save),
                  ),
                ),
          ),
        ),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: [
            CircleAvatar(
              radius: 44,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                LucideIcons.keyRound,
                size: 40,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.noAccountsYet,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.noAccountsBody,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeStatePanel extends StatelessWidget {
  const _HomeStatePanel({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
  });
  final IconData icon;
  final String title, body, action;
  final VoidCallback onAction;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 32,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    ),
  );
}
