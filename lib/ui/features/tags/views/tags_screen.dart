import 'package:authora/ui/core/design/app_empty_state.dart';
import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/repositories/tag_repository.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:authora/ui/core/design/app_dialog.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_page.dart';
import 'package:authora/ui/core/design/app_prompt_sheet.dart';
import 'package:authora/ui/core/design/app_spinner.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:authora/ui/core/design/app_message.dart';
import 'package:material_ui/material_ui.dart';

class TagsScreen extends StatefulWidget {
  const TagsScreen({super.key});

  @override
  State<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends State<TagsScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
  }

  Future<void> _mutate(Future<void> Function(TagRepository) operation) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await operation(context.read<TagRepository>());
      if (!mounted) return;
      context.read<TagQueryBloc>().add(const TagQueryEvent.refresh());
      context.read<AuthenticatorQueryBloc>()
        ..add(const AuthenticatorQueryEvent.filterTag(null))
        ..add(const AuthenticatorQueryEvent.refresh());
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showMessage(context.l10n.tagSaveFailed);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([String? tag]) async {
    final l10n = context.l10n;
    final result = await showAppPromptSheet(
      context: context,
      title: tag == null ? l10n.addNewTag : l10n.renameTag,
      label: l10n.tagName,
      requiredMessage: l10n.tagNameRequired,
      initialValue: tag ?? '',
      maxLength: 64,
    );
    if (!mounted || result == null) return;
    await _mutate((repository) async {
      if (tag == null) {
        await repository.createTag(result);
      } else {
        await repository.renameTag(tag, result);
      }
    });
  }

  Future<void> _delete(String tag) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.deleteTagTitle,
      message: l10n.deleteTagBody,
      confirmLabel: l10n.remove,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (!mounted || !confirmed) return;
    await _mutate((repository) => repository.deleteTag(tag));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppPage(
      title: l10n.manageTags,
      bottomAction: FilledButton.icon(
        onPressed: _busy ? null : () => _edit(),
        icon: _busy ? const AppSpinner() : const Icon(LucideIcons.plus),
        label: Text(l10n.addNewTag),
      ),
      child: BlocBuilder<TagQueryBloc, TagQueryState>(
        builder: (context, state) => switch (state.status) {
          TagQueryStatus.initial || TagQueryStatus.loading => const Center(
            child: CircularProgressIndicator(),
          ),
          TagQueryStatus.error => AppEmptyState(
            icon: LucideIcons.circleAlert,
            title: l10n.manageTags,
            message: l10n.tagsLoadFailed,
            action: OutlinedButton(
              onPressed: () => context.read<TagQueryBloc>().add(
                const TagQueryEvent.refresh(),
              ),
              child: Text(l10n.retry),
            ),
          ),
          _ when state.tags.isEmpty => AppEmptyState(
            icon: LucideIcons.tag,
            title: l10n.noTagsYet,
            message: l10n.noTagsBody,
          ),
          _ => AppPageList(
            children: [
              AppGroup(
                children: [
                  for (final tag in state.tags)
                    AppTile.navigation(
                      icon: LucideIcons.tag,
                      title: tag,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l10n.renameTag,
                            onPressed: _busy ? null : () => _edit(tag),
                            icon: const Icon(LucideIcons.pencil),
                          ),
                          IconButton(
                            tooltip: l10n.remove,
                            onPressed: _busy ? null : () => _delete(tag),
                            icon: const Icon(LucideIcons.trash2),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        },
      ),
    );
  }
}
