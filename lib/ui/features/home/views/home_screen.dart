import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/domain/models/generated_code.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_state.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:auth_app/ui/core/account_service_icon.dart';
import 'package:auth_app/ui/core/adaptive_card_collection.dart';
import 'package:auth_app/ui/core/tag_pill.dart';
import 'package:auth_app/ui/features/add_account/views/add_account_menu.dart';
import 'package:auth_app/ui/features/add_account/views/add_account_sheet.dart';
import 'package:auth_app/ui/features/home/views/account_details_sheet.dart';
import 'package:auth_app/ui/features/home/views/account_token_pair.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
                  icon: const Icon(Icons.refresh_rounded),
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
  bool _searchExpanded = false;
  bool _addMenuOpen = false;
  final _searchController = TextEditingController();
  final _searchFocus = FocusNode();
  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() => _searchExpanded = !_searchExpanded);
    if (_searchExpanded) {
      context.read<AuthenticatorQueryBloc>().add(
        const AuthenticatorQueryEvent.filterTag(null),
      );
      _searchFocus.requestFocus();
    } else {
      _searchFocus.unfocus();
      _searchController.clear();
      context.read<AuthenticatorQueryBloc>().add(
        const AuthenticatorQueryEvent.search(''),
      );
    }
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
    return BlocListener<TagMutationBloc, TagMutationState>(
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
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.shield_rounded,
                        size: 20,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(l10n.appTitle),
                  ],
                ),
                actions: [
                  IconButton(
                    tooltip: l10n.sortAccounts,
                    onPressed: () => _showSort(context),
                    icon: const Icon(Icons.filter_list_rounded),
                  ),
                  IconButton(
                    tooltip: l10n.settingsTooltip,
                    onPressed: () => context.pushNamed(RouteNames.settings),
                    icon: const Icon(Icons.settings_outlined),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body:
                  state.status == AuthenticatorQueryStatus.loading ||
                      state.status == AuthenticatorQueryStatus.initial
                  ? const Center(child: CircularProgressIndicator())
                  : Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  layoutBuilder: (current, previous) => Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      ...previous,
                                      ?current,
                                    ],
                                  ),
                                  child: _searchExpanded
                                      ? TextField(
                                          key: const ValueKey('home-search'),
                                          controller: _searchController,
                                          focusNode: _searchFocus,
                                          onTapOutside: (_) {
                                            _searchFocus.unfocus();
                                            if (_searchExpanded &&
                                                _searchController.text
                                                    .trim()
                                                    .isEmpty) {
                                              _toggleSearch();
                                            }
                                          },
                                          onChanged: (value) => context
                                              .read<AuthenticatorQueryBloc>()
                                              .add(
                                                AuthenticatorQueryEvent.search(
                                                  value,
                                                ),
                                              ),
                                          decoration: InputDecoration(
                                            hintText: l10n.searchAccounts,
                                            prefixIcon: const Icon(
                                              Icons.search_rounded,
                                            ),
                                            suffixIcon: IconButton(
                                              key: const ValueKey(
                                                'close-search',
                                              ),
                                              tooltip: l10n.closeSearch,
                                              onPressed: _toggleSearch,
                                              icon: const Icon(
                                                Icons.close_rounded,
                                              ),
                                            ),
                                          ),
                                        )
                                      : _HomeTagFilters(
                                          key: const ValueKey('home-tags'),
                                          selected: state.selectedTag,
                                        ),
                                ),
                              ),
                              if (!_searchExpanded) ...[
                                const SizedBox(width: 8),
                                IconButton(
                                  key: const ValueKey('toggle-search'),
                                  tooltip: l10n.searchAccounts,
                                  onPressed: _toggleSearch,
                                  icon: const Icon(Icons.search_rounded),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: state.codes.isEmpty
                                ? state.selectedTag != null ||
                                          state.query.isNotEmpty
                                      ? Center(
                                          child: Text(
                                            l10n.noMatchingAccounts,
                                          ),
                                        )
                                      : _EmptyState(
                                          onAdd: () => _showAddMenu(context),
                                        )
                                : AdaptiveCardCollection(
                                    grid: gridView,
                                    itemCount: state.codes.length,
                                    itemBuilder: (context, index) => _CodeCard(
                                      key: ValueKey(
                                        state.codes[index].accountId,
                                      ),
                                      item: state.codes[index],
                                      hideCode: hideCodes,
                                      showNextCode: showNextCode,
                                      tapToCopyEnabled: tapToCopyEnabled,
                                      showAccountName: showAccountName,
                                      onLongPress: () => _CardActions(
                                        item: state.codes[index],
                                      ).show(context),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
              floatingActionButton: FloatingActionButton.extended(
                onPressed: () => _showAddMenu(context),
                icon: Icon(
                  _addMenuOpen ? Icons.close_rounded : Icons.add_rounded,
                ),
                label: Text(_addMenuOpen ? l10n.closeAction : l10n.addAccount),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showAddMenu(BuildContext context) async {
    if (_addMenuOpen) return;
    setState(() => _addMenuOpen = true);
    final action = await showDialog<AddAccountMethod>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: .7),
      builder: (_) => const AddAccountMenu(),
    );
    if (!mounted) return;
    setState(() => _addMenuOpen = false);
    if (action == null || !context.mounted) return;
    _showAdd(context, switch (action) {
      AddAccountMethod.gallery => const AddAccountSheet.gallery(),
      AddAccountMethod.manual => const AddAccountSheet.manual(),
      AddAccountMethod.scan => const AddAccountSheet.scan(),
    });
  }

  void _showAdd(BuildContext context, AddAccountSheet page) {
    context.read<AuthenticatorMutationBloc>().add(
      const AuthenticatorMutationEvent.reset(),
    );
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(
              value: context.read<AuthenticatorMutationBloc>(),
            ),
            BlocProvider.value(value: context.read<TagQueryBloc>()),
            BlocProvider.value(value: context.read<TagMutationBloc>()),
          ],
          child: page,
        ),
      ),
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
                Navigator.of(sheetContext).pop();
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
                                  Icons.check_rounded,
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

class _CodeCard extends StatelessWidget {
  const _CodeCard({
    super.key,
    required this.item,
    required this.hideCode,
    required this.showNextCode,
    required this.tapToCopyEnabled,
    required this.showAccountName,
    required this.onLongPress,
  });
  final GeneratedCode item;
  final bool hideCode;
  final bool showNextCode;
  final bool tapToCopyEnabled;
  final bool showAccountName;
  final VoidCallback onLongPress;

  bool get _isHotp => item.kind == 'hotp';
  bool get _isSteam => item.kind == 'steam';
  bool get _isLegacyPin => item.kind == 'motp' || item.kind == 'yaotp';
  bool get _isTimed => !_isHotp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: scheme.primary.withValues(alpha: .12)),
      ),
      elevation: 2,
      shadowColor: scheme.primary.withValues(alpha: .12),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          InkWell(
            onTap: tapToCopyEnabled ? () => _copyCode(context) : null,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AccountServiceIcon(
                        issuer: item.issuer,
                        iconSlug: item.iconSlug,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.issuer,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                _TypeBadge(kind: item.kind),
                              ],
                            ),
                            if (showAccountName) ...[
                              const SizedBox(height: 4),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                            if (_isHotp && item.counter != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.counterLabel(item.counter!),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (item.pinRequired)
                    _PinPrompt(accountId: item.accountId, kind: item.kind)
                  else if (_isHotp && item.code.isEmpty)
                    Text(context.l10n.generateToReveal)
                  else
                    AccountTokenPair(
                      code: item.code,
                      nextCode: item.nextCode,
                      kind: item.kind,
                      hideCode: hideCode,
                      showNextCode: showNextCode && !_isHotp && !_isSteam,
                      nextLabel: context.l10n.nextLabel,
                      onNextTap: tapToCopyEnabled && item.nextCode != null
                          ? () => _copyCode(context, code: item.nextCode)
                          : null,
                    ),
                  if (_isHotp) ...[
                    const SizedBox(height: 8),
                    _HotpGenerateButton(item: item),
                  ],
                  if (_isLegacyPin && !item.pinRequired) ...[
                    const SizedBox(height: 4),
                    _PinActions(accountId: item.accountId),
                  ],
                  if (item.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in item.tags)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '#$tag',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_isTimed && (item.progress ?? 1) >= 0)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: SizedBox(
                width: 4,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: .12),
                  ),
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: item.progress ?? 1),
                      duration: const Duration(seconds: 1),
                      builder: (context, value, _) => FractionallySizedBox(
                        heightFactor: value,
                        widthFactor: 1,
                        child: ColoredBox(
                          color: value > .5
                              ? Color.lerp(
                                  const Color(0xFFFF8A00),
                                  scheme.primary,
                                  (value - .5) * 2,
                                )!
                              : Color.lerp(
                                  const Color(0xFFFF2D2D),
                                  const Color(0xFFFF8A00),
                                  value * 2,
                                )!,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _copyCode(BuildContext context, {String? code}) {
    final l10n = context.l10n;
    if (hideCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.showCodesInSettings),
        ),
      );
      return;
    }
    final value = code ?? item.code;
    if (item.pinRequired || value.isEmpty) return;
    // Copy never advances an HOTP counter: only the visible code is copied.
    context.read<SecurityMutationBloc>().add(
      SecurityMutationEvent.copySensitiveCode(value),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.codeCopied(item.issuer))),
    );
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.kind});
  final String kind;

  @override
  Widget build(BuildContext context) {
    final label = switch (kind) {
      'hotp' => 'HOTP',
      'steam' => 'Steam',
      'motp' => 'Legacy',
      'yaotp' => 'Legacy',
      _ => null,
    };
    if (label == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(left: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onSecondaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _HotpGenerateButton extends StatelessWidget {
  const _HotpGenerateButton({required this.item});
  final GeneratedCode item;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<AuthenticatorMutationBloc, AuthenticatorMutationState>(
        builder: (context, state) {
          final busy = state.status == AuthenticatorMutationStatus.inProgress;
          return FilledButton.tonalIcon(
            onPressed: busy
                ? null
                : () => context.read<AuthenticatorMutationBloc>().add(
                    AuthenticatorMutationEvent.advanceHotp(item.accountId),
                  ),
            icon: busy
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded, size: 18),
            label: Text(context.l10n.generateNextCode),
          );
        },
      );
}

class _PinActions extends StatelessWidget {
  const _PinActions({required this.accountId});
  final String accountId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          onPressed: () => context.read<AuthenticatorQueryBloc>().add(
            AuthenticatorQueryEvent.clearPin(accountId),
          ),
          icon: const Icon(Icons.lock_outline_rounded, size: 16),
          label: Text(l10n.forgetPin),
        ),
        TextButton.icon(
          onPressed: () => _confirmRemoveSavedPin(context),
          icon: const Icon(Icons.delete_outline_rounded, size: 16),
          label: Text(l10n.removeSavedPin),
        ),
      ],
    );
  }

  Future<void> _confirmRemoveSavedPin(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.removeSavedPinTitle),
        content: Text(
          dialogContext.l10n.removeSavedPinBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.remove),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthenticatorMutationBloc>().add(
        AuthenticatorMutationEvent.clearStoredPin(accountId),
      );
    }
  }
}

class _PinPrompt extends StatefulWidget {
  const _PinPrompt({required this.accountId, required this.kind});
  final String accountId;
  final String kind;

  @override
  State<_PinPrompt> createState() => _PinPromptState();
}

class _PinPromptState extends State<_PinPrompt> {
  late final FormGroup form;

  @override
  void initState() {
    super.initState();
    form = FormGroup({
      'pin': FormControl<String>(
        validators: [
          Validators.required,
          Validators.pattern(r'^\d+$'),
          Validators.minLength(4),
          Validators.maxLength(widget.kind == 'motp' ? 4 : 16),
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReactiveForm(
      formGroup: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.enterPinToReveal,
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: ReactiveTextField<String>(
                  formControlName: 'pin',
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  validationMessages: {
                    ValidationMessage.required: (_) => l10n.enterPinRequired,
                    'pattern': (_) => l10n.digitsOnly,
                    'minLength': (_) => l10n.atLeast4Digits,
                    'maxLength': (_) => l10n.atMost16Digits,
                  },
                  decoration: InputDecoration(
                    hintText: l10n.pinHint,
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ReactiveFormConsumer(
                builder: (context, formGroup, _) => FilledButton(
                  onPressed: formGroup.valid
                      ? () {
                          final pin = formGroup.control('pin').value as String;
                          context.read<AuthenticatorQueryBloc>().add(
                            AuthenticatorQueryEvent.submitPin(
                              accountId: widget.accountId,
                              pin: pin.trim(),
                            ),
                          );
                          formGroup.control('pin').reset();
                        }
                      : null,
                  child: Text(l10n.reveal),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => _offerSavePin(context),
            child: Text(l10n.savePinInVault),
          ),
        ],
      ),
    );
  }

  Future<void> _offerSavePin(BuildContext context) async {
    final pinControl = form.control('pin');
    final pin = (pinControl.value as String?)?.trim() ?? '';
    if (pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterPinFirst)),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.savePinTitle),
        content: Text(
          dialogContext.l10n.savePinBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.savePin),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<AuthenticatorMutationBloc>().add(
        AuthenticatorMutationEvent.setStoredPin(
          id: widget.accountId,
          pin: pin,
        ),
      );
    }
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
    final action = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
                      icon: Icons.edit_outlined,
                    ),
                    (
                      id: 'qr',
                      label: l10n.qrCodeAction,
                      icon: Icons.qr_code_rounded,
                    ),
                    (
                      id: 'tag',
                      label: l10n.addTagAction,
                      icon: Icons.sell_outlined,
                    ),
                    (
                      id: 'trash',
                      label: l10n.trashTitle,
                      icon: Icons.delete_outline_rounded,
                    ),
                  ])
                    _AccountActionTile(
                      label: action.label,
                      icon: action.icon,
                      color: action.id == 'trash'
                          ? Theme.of(sheetContext).colorScheme.error
                          : Theme.of(sheetContext).colorScheme.primary,
                      onTap: () => Navigator.pop(sheetContext, action.id),
                    ),
                ],
              ),
              if (item.kind == 'hotp')
                ListTile(
                  leading: const Icon(Icons.sync_rounded),
                  title: Text(l10n.resyncCounterAction),
                  onTap: () => Navigator.pop(sheetContext, 'resync'),
                ),
            ],
          ),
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
        context.read<AuthenticatorMutationBloc>().add(
          AuthenticatorMutationEvent.remove(item.accountId),
        );
      case 'resync':
        _showResyncDialog(context);
    }
  }

  void _showResyncDialog(BuildContext context) {
    showDialog<void>(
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
        Navigator.pop(context);
        context.read<AuthenticatorQueryBloc>().add(
          const AuthenticatorQueryEvent.refresh(),
        );
      }
    },
    child: AlertDialog(
      title: Text(context.l10n.resyncCounterTitle),
      content: ReactiveForm(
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
              decoration: InputDecoration(
                labelText: context.l10n.counterField,
                border: const OutlineInputBorder(),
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
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        ReactiveForm(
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
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;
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
              child: const Icon(Icons.password_rounded, size: 40),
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
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.qr_code_scanner),
              label: Text(l10n.addFirstAccount),
            ),
          ],
        ),
      ),
    );
  }
}
