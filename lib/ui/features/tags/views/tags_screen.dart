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
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.tagSaveFailed)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit([String? tag]) async {
    var name = tag ?? '';
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          tag == null ? context.l10n.addNewTag : context.l10n.renameTag,
        ),
        content: Form(
          key: formKey,
          child: TextFormField(
            initialValue: name,
            autofocus: true,
            maxLength: 64,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: context.l10n.tagName),
            onChanged: (value) => name = value,
            validator: (value) => value == null || value.trim().isEmpty
                ? context.l10n.tagName
                : null,
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(name.trim());
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.of(context).pop(name.trim());
              }
            },
            child: Text(context.l10n.save),
          ),
        ],
      ),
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.manageTags)),
    bottomNavigationBar: SafeArea(
      top: false,
      minimum: const EdgeInsets.all(16),
      child: FilledButton.icon(
        onPressed: _busy ? null : () => _edit(),
        icon: _busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(LucideIcons.plus),
        label: Text(context.l10n.addNewTag),
      ),
    ),
    body: BlocBuilder<TagQueryBloc, TagQueryState>(
      builder: (context, state) {
        if (state.status == TagQueryStatus.initial ||
            state.status == TagQueryStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == TagQueryStatus.error) {
          return Center(
            child: TextButton.icon(
              onPressed: () => context.read<TagQueryBloc>().add(
                const TagQueryEvent.refresh(),
              ),
              icon: const Icon(LucideIcons.refreshCw),
              label: Text(context.l10n.tagsLoadFailed),
            ),
          );
        }
        if (state.tags.isEmpty) {
          return AppEmptyState(
            icon: LucideIcons.tag,
            title: context.l10n.noTagsYet,
            message: context.l10n.noTagsBody,
          );
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppGroup(
              children: [
                for (final tag in state.tags)
                  AppTile.navigation(
                    icon: LucideIcons.tag,
                    title: tag,
                    trailingOverride: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: context.l10n.renameTag,
                          onPressed: _busy ? null : () => _edit(tag),
                          icon: const Icon(LucideIcons.pencil),
                        ),
                        IconButton(
                          tooltip: context.l10n.remove,
                          onPressed: _busy ? null : () => _delete(tag),
                          icon: Icon(
                            LucideIcons.trash2,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );
}
