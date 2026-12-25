import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/services/temporary_file_cleanup.dart';
import 'package:authora/design_system/tokens.dart';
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
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:authora/ui/core/adaptive_card_collection.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_action_sheet.dart';
import 'package:authora/ui/core/design/app_empty_state.dart';
import 'package:authora/ui/core/design/app_page.dart';
import 'package:authora/ui/core/design/app_search_field.dart';
import 'package:authora/ui/core/tag_pill.dart';
import 'package:authora/ui/features/add_account/views/add_account_menu.dart';
import 'package:authora/ui/features/home/views/account_code_card.dart';
import 'package:authora/ui/features/home/views/account_details_sheet.dart';
import 'package:authora/ui/features/home/views/trash_confirmation.dart';
// ignore: deprecated_member_use
import 'package:authora/ui/core/design/app_message.dart';
import 'package:authora/ui/features/home/views/counter_resync_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Tag filters above the list. Hidden until a tag exists, so people who do not
/// use tags never see the feature.
class _HomeTagFilters extends StatelessWidget {
  const _HomeTagFilters({required this.selected});
  final String? selected;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TagQueryBloc, TagQueryState>(
        builder: (context, state) {
          final failed = state.status == TagQueryStatus.error;
          if (state.tags.isEmpty && !failed) return const SizedBox.shrink();
          final l10n = context.l10n;
          void filter(String? tag) => context
              .read<AuthenticatorQueryBloc>()
              .add(AuthenticatorQueryEvent.filterTag(tag));
          return SingleChildScrollView(
            key: const ValueKey('home-tags'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              Space.s2,
              12,
              Space.s2,
              0,
            ),
            child: Row(
              spacing: Space.s1,
              children: [
                TagPill(
                  key: const ValueKey('all-tag-filter'),
                  minHeight: Sizes.controlMd,
                  label: l10n.allTags,
                  compact: true,
                  selected: selected == null,
                  onTap: () => filter(null),
                ),
                for (final tag in state.tags)
                  TagPill(
                    key: ValueKey('tag-filter-$tag'),
                    minHeight: Sizes.controlMd,
                    label: tag,
                    compact: true,
                    selected: selected?.toLowerCase() == tag.toLowerCase(),
                    onTap: () => filter(tag),
                  ),
                if (failed)
                  IconButton(
                    tooltip: l10n.tagsLoadFailed,
                    onPressed: () => context.read<TagQueryBloc>().add(
                      const TagQueryEvent.refresh(),
                    ),
                    icon: const Icon(LucideIcons.refreshCw),
                  )
                else
                  IconButton(
                    key: const ValueKey('manage-tags'),
                    tooltip: l10n.manageTags,
                    onPressed: () => context.pushNamed(RouteNames.tags),
                    icon: const Icon(LucideIcons.settings2),
                  ),
              ],
            ),
          );
        },
      );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
    final securityLoaded = context.select(
      (SecurityQueryBloc bloc) =>
          bloc.state.status == SecurityQueryStatus.loaded,
    );
    final storedHideCodes = context.select(
      (SecurityQueryBloc bloc) => bloc.state.hideCodes,
    );
    final showNextCode = context.select(
      (SecurityQueryBloc bloc) => bloc.state.showNextCode,
    );
    final tapToCopyEnabled = context.select(
      (SecurityQueryBloc bloc) => bloc.state.tapToCopyEnabled,
    );
    final storedShowAccountName = context.select(
      (SecurityQueryBloc bloc) => bloc.state.showAccountName,
    );
    final gridView = context.select(
      (SecurityQueryBloc bloc) => bloc.state.gridViewEnabled,
    );
    // Until the critical settings load, behave as if the privacy preferences
    // are on: a code or account name must never flash before its stored
    // preference is known.
    final hideCodes = !securityLoaded || storedHideCodes;
    final showAccountName = securityLoaded && storedShowAccountName;
    return BlocListener<TagMutationBloc, TagMutationState>(
      listener: (context, mutation) {
        if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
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
          if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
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
            ScaffoldMessenger.of(context)
                .showMessage(localizeMessage(l10n, mutation.message));
          } else if (mutation.status == AuthenticatorMutationStatus.failure) {
            ScaffoldMessenger.of(context).showMessage(
              mutation.message == null
                  ? l10n.couldNotUpdateAccount
                  : localizeMessage(l10n, mutation.message),
            );
          }
        },
        child: BlocBuilder<AuthenticatorQueryBloc, AuthenticatorQueryState>(
          builder: (context, state) {
            final l10n = context.l10n;
            final filtered =
                state.selectedTag != null || state.query.isNotEmpty;
            final hasAccounts = state.codes.isNotEmpty || filtered;
            return Scaffold(
              appBar: AppBar(
                title: Text(l10n.navCodes),
                actions: [
                  if (!context.isCompact)
                    IconButton(
                      key: const ValueKey('toggle-card-layout'),
                      tooltip: gridView ? l10n.showListView : l10n.showGridView,
                      onPressed: () => context.read<SecurityMutationBloc>().add(
                        SecurityMutationEvent.setGridView(!gridView),
                      ),
                      icon: Icon(
                        gridView ? LucideIcons.list : LucideIcons.layoutGrid,
                      ),
                    ),
                  IconButton(
                    tooltip: l10n.sortAccounts,
                    onPressed: () => _showSort(context),
                    icon: const Icon(LucideIcons.arrowUpDown),
                  ),
                  // Adding is rare and copying is daily: up here the button is
                  // always visible and never covers a code.
                  IconButton.filled(
                    key: const ValueKey('add-account'),
                    tooltip: l10n.addAccount,
                    style: IconButton.styleFrom(
                      backgroundColor: context.scheme.primary,
                      foregroundColor: context.scheme.onPrimary,
                      minimumSize: const Size.square(Sizes.controlMd),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(Radii.sm),
                      ),
                    ),
                    onPressed: () => _showAddMenu(context),
                    icon: const Icon(LucideIcons.plus),
                  ),
                  const SizedBox(width: Space.s1),
                ],
              ),
              body: SafeArea(
                top: false,
                bottom: false,
                child:
                    state.status == AuthenticatorQueryStatus.loading ||
                        state.status == AuthenticatorQueryStatus.initial
                    ? const Center(child: CircularProgressIndicator())
                    : AppPageWidth(
                        maxWidth: 1040,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Nothing to search or filter in an empty vault.
                            if (hasAccounts) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  Space.s2,
                                  Space.s1,
                                  Space.s2,
                                  0,
                                ),
                                child: AppSearchField(
                                  fieldKey: const ValueKey('home-search'),
                                  clearKey: const ValueKey('clear-search'),
                                  hint: l10n.searchAccounts,
                                  controller: _searchController,
                                  focusNode: _searchFocus,
                                  onChanged: (value) => context
                                      .read<AuthenticatorQueryBloc>()
                                      .add(
                                        AuthenticatorQueryEvent.search(value),
                                      ),
                                  clearTooltip: l10n.clearSearch,
                                  onClear: state.query.isEmpty
                                      ? null
                                      : _clearSearch,
                                ),
                              ),
                              _HomeTagFilters(selected: state.selectedTag),
                            ],
                            Expanded(
                              child:
                                  state.status == AuthenticatorQueryStatus.error
                                  ? AppEmptyState(
                                      icon: LucideIcons.circleAlert,
                                      title: l10n.accountsLoadFailed,
                                      message: l10n.accountsLoadFailedHint,
                                      action: OutlinedButton(
                                        onPressed: () => context
                                            .read<AuthenticatorQueryBloc>()
                                            .add(
                                              const AuthenticatorQueryEvent.load(),
                                            ),
                                        child: Text(l10n.retry),
                                      ),
                                    )
                                  : state.codes.isNotEmpty
                                  ? AdaptiveCardCollection(
                                      padding: EdgeInsets.fromLTRB(
                                        Space.s2,
                                        12,
                                        Space.s2,
                                        Space.s3 +
                                            MediaQuery.paddingOf(context)
                                                .bottom,
                                      ),
                                      grid: gridView,
                                      itemCount: state.codes.length,
                                      itemBuilder: (context, index) {
                                        final item = state.codes[index];
                                        return AccountCodeCard(
                                          key: ValueKey(item.accountId),
                                          item: item,
                                          hideCode: hideCodes,
                                          showNextCode: showNextCode,
                                          tapToCopyEnabled: tapToCopyEnabled,
                                          showAccountName: showAccountName,
                                          onMore: () => _CardActions(
                                            item: item,
                                            showLabel: showAccountName,
                                          ).show(context),
                                        );
                                      },
                                    )
                                  : filtered
                                  ? AppEmptyState(
                                      icon: LucideIcons.searchX,
                                      title: l10n.noMatchingAccounts,
                                      message: l10n.noMatchingAccountsHint,
                                      action: OutlinedButton(
                                        onPressed: _clearFilters,
                                        child: Text(l10n.clearFilters),
                                      ),
                                    )
                                  : AppEmptyState(
                                      icon: LucideIcons.keyRound,
                                      title: l10n.noAccountsYet,
                                      message: l10n.noAccountsBody,
                                      action: FilledButton.icon(
                                        onPressed: () => _showAddMenu(context),
                                        icon: const Icon(LucideIcons.plus),
                                        label: Text(l10n.addAccount),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _showAddMenu(BuildContext context) async {
    final action = await showAdaptivePopup<AddAccountMethod>(
      context: context,
      builder: (_) => const AddAccountMenu(),
    );
    if (action == null || !context.mounted) return;
    if (action == AddAccountMethod.gallery) {
      XFile? image;
      try {
        image = await context.read<NativeInteractionTracker>().run(
          () => ImagePicker().pickImage(source: ImageSource.gallery),
        );
      } on PlatformException {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showMessage(context.l10n.couldNotOpenPhotos);
        }
        return;
      }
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

  Future<void> _showSort(BuildContext context) async {
    final l10n = context.l10n;
    final securityQuery = context.read<SecurityQueryBloc>();
    final securityMutation = context.read<SecurityMutationBloc>();
    final authenticatorQuery = context.read<AuthenticatorQueryBloc>();
    final sort = await showAppChoiceSheet<String>(
      context: context,
      title: l10n.sortAccounts,
      selected: securityQuery.state.accountSort,
      choices: [
        (value: 'nameAsc', label: l10n.sortNameAsc),
        (value: 'nameDesc', label: l10n.sortNameDesc),
        (value: 'newest', label: l10n.sortNewest),
        (value: 'oldest', label: l10n.sortOldest),
      ],
    );
    if (sort == null || !context.mounted) return;
    // Subscribe before dispatching so the terminal state cannot be missed.
    final settled = securityMutation.stream.firstWhere(
      (state) =>
          state.status == SecurityMutationStatus.success ||
          state.status == SecurityMutationStatus.failure,
    );
    securityMutation.add(SecurityMutationEvent.setAccountSort(sort));
    final SecurityMutationState result;
    try {
      result = await settled;
    } catch (_) {
      return;
    }
    if (!context.mounted) return;
    if (result.status == SecurityMutationStatus.success) {
      authenticatorQuery.add(AuthenticatorQueryEvent.setSort(sort));
    } else {
      ScaffoldMessenger.of(context).showMessage(
        localizeMessage(l10n, result.message ?? 'Could not save settings.'),
      );
    }
  }
}

class _CardActions {
  const _CardActions({required this.item, required this.showLabel});

  final GeneratedCode item;

  /// Account labels follow the "Show account name" privacy setting.
  final bool showLabel;

  Future<void> show(BuildContext context) async {
    final l10n = context.l10n;
    final action = await showAppActionSheet<String>(
      context: context,
      title: item.issuer,
      subtitle: showLabel ? item.label : null,
      leading: ConfiguredAccountServiceIcon(
        issuer: item.issuer,
        iconSlug: item.iconSlug,
      ),
      sections: [
        AppActionSheetSection(
          items: [
            AppActionSheetItem(
              id: 'edit',
              title: l10n.editAccount,
              icon: LucideIcons.pencil,
            ),
            AppActionSheetItem(
              id: 'tag',
              title: l10n.addTagAction,
              icon: LucideIcons.tag,
            ),
            AppActionSheetItem(
              id: 'qr',
              title: l10n.qrCodeAction,
              icon: LucideIcons.qrCode,
            ),
            if (item.kind == 'hotp')
              AppActionSheetItem(
                id: 'resync',
                title: l10n.resyncCounterAction,
                icon: LucideIcons.refreshCw,
              ),
          ],
        ),
        // On its own so it cannot be hit while aiming for a safe action.
        AppActionSheetSection(
          items: [
            AppActionSheetItem(
              id: 'trash',
              title: l10n.moveToTrashAction,
              icon: LucideIcons.trash2,
              destructive: true,
            ),
          ],
        ),
      ],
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
        _showResync(context);
    }
  }

  void _showResync(BuildContext context) {
    showAdaptivePopup<void>(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<AuthenticatorMutationBloc>(),
        child: CounterResyncSheet(
          accountId: item.accountId,
          currentCounter: item.counter,
        ),
      ),
    );
  }
}
