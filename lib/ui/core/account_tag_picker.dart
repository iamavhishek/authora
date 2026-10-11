import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/domain/models/tag_names.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:auth_app/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_event.dart';
import 'package:auth_app/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:auth_app/ui/core/tag_pill.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AccountTagPicker extends StatelessWidget {
  const AccountTagPicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.queryBloc,
    required this.mutationBloc,
    this.enabled = true,
  });
  final List<String> value;
  final ValueChanged<List<String>> onChanged;
  final TagQueryBloc queryBloc;
  final TagMutationBloc mutationBloc;
  final bool enabled;

  Future<void> _create(BuildContext context) async {
    final l10n = context.l10n;
    var name = '';
    var submitted = false;
    final form = GlobalKey<FormState>();
    final result = await showDialog<String>(
      useRootNavigator: false,
      context: context,
      builder: (context) => BlocConsumer<TagMutationBloc, TagMutationState>(
        bloc: mutationBloc,
        listener: (context, state) {
          if (submitted &&
              state.status == TagMutationStatus.success &&
              state.createdTag != null) {
            context.pop(state.createdTag);
          }
        },
        builder: (context, state) {
          final busy = state.status == TagMutationStatus.inProgress;
          void submit() {
            if (busy || !form.currentState!.validate()) return;
            submitted = true;
            mutationBloc.add(TagMutationEvent.create(name.trim()));
          }

          return AlertDialog(
            title: Text(l10n.addNewTag),
            content: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    autofocus: true,
                    enabled: !busy,
                    maxLength: 64,
                    decoration: InputDecoration(labelText: l10n.tagName),
                    onChanged: (value) => name = value,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? l10n.tagName
                        : null,
                    onFieldSubmitted: (_) => submit(),
                  ),
                  if (submitted && state.status == TagMutationStatus.failure)
                    Text(
                      l10n.tagSaveFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: busy ? null : () => context.pop(),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: busy ? null : submit,
                child: Text(l10n.addNewTag),
              ),
            ],
          );
        },
      ),
    );
    if (!context.mounted || result == null) return;
    queryBloc.add(const TagQueryEvent.refresh());
    onChanged(TagNames.normalize([...value, result]));
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<TagQueryBloc, TagQueryState>(
        bloc: queryBloc,
        builder: (context, state) {
          final tags = TagNames.normalize([...state.tags, ...value]);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.tagsLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final tag in tags)
                    TagPill(
                      label: tag,
                      selected: value.any(
                        (v) => v.toLowerCase() == tag.toLowerCase(),
                      ),
                      onTap: enabled
                          ? () {
                              final selected = value.any(
                                (v) => v.toLowerCase() == tag.toLowerCase(),
                              );
                              onChanged(
                                selected
                                    ? value
                                          .where(
                                            (v) =>
                                                v.toLowerCase() !=
                                                tag.toLowerCase(),
                                          )
                                          .toList()
                                    : [...value, tag],
                              );
                            }
                          : null,
                    ),
                  TagPill(
                    label: context.l10n.addNewTag,
                    icon: LucideIcons.plus,
                    onTap: enabled ? () => _create(context) : null,
                  ),
                ],
              ),
              if (state.status == TagQueryStatus.error)
                TextButton(
                  onPressed: () => queryBloc.add(const TagQueryEvent.refresh()),
                  child: Text(context.l10n.tagsLoadFailed),
                ),
            ],
          );
        },
      );
}
