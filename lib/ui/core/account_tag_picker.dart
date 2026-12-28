import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/domain/models/tag_names.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_event.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_state.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_state.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/design/app_prompt_sheet.dart';
import 'package:authora/ui/core/tag_pill.dart';
import 'package:material_ui/material_ui.dart';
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
    String? created;
    final result = await showAppPromptSheet(
      context: context,
      title: l10n.addNewTag,
      label: l10n.tagName,
      requiredMessage: l10n.tagNameRequired,
      submitLabel: l10n.addNewTag,
      maxLength: 64,
      onSubmit: (name) async {
        final settled = mutationBloc.stream.firstWhere(
          (state) =>
              state.status == TagMutationStatus.failure ||
              (state.status == TagMutationStatus.success &&
                  state.createdTag != null),
        );
        mutationBloc.add(TagMutationEvent.create(name));
        try {
          created = (await settled).createdTag;
        } on StateError {
          // The bloc closed with the screen.
        }
        return created == null ? l10n.tagSaveFailed : null;
      },
    );
    if (!context.mounted || result == null) return;
    queryBloc.add(const TagQueryEvent.refresh());
    onChanged(TagNames.normalize([...value, created ?? result]));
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
              Text(context.l10n.tagsLabel, style: context.text.labelLarge),
              const SizedBox(height: Space.s1),
              Wrap(
                spacing: Space.s1,
                runSpacing: Space.s1,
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
