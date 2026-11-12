import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/repositories/tag_repository.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      useRootNavigator: false,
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
                context.pop(name.trim());
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                context.pop(name.trim());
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
    final confirmed = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteTagTitle),
        content: Text(context.l10n.deleteTagBody),
        actions: [
          TextButton(
            onPressed: () => context.pop(false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => context.pop(true),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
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
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    LucideIcons.tag,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    context.l10n.noTagsYet,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(context.l10n.noTagsBody, textAlign: TextAlign.center),
                ],
              ),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.tags.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final tag = state.tags[index];
            return Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Icon(
                  LucideIcons.tag,
                  color: Theme.of(context).colorScheme.primary,
                ),
                title: Text(tag),
                trailing: Row(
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
                      icon: const Icon(LucideIcons.trash2),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
