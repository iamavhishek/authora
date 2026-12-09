import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Shared frame for a settings sub-page.
///
/// Owns the app bar, the width-capped scrolling column, the settings-load
/// error banner and the snackbars for security writes, so each page only
/// declares its own rows.
class SettingsPageShell extends StatelessWidget {
  const SettingsPageShell({
    super.key,
    required this.title,
    required this.content,
  });

  final String title;
  final List<Widget> Function(BuildContext context, SecurityQueryState state)
  content;

  @override
  Widget build(BuildContext context) =>
      BlocListener<SecurityMutationBloc, SecurityMutationState>(
        listener: (context, mutation) {
          if (mutation.status == SecurityMutationStatus.success) {
            if (mutation.message case final message?) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(localizeMessage(context.l10n, message))),
              );
            }
          } else if (mutation.status == SecurityMutationStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  localizeMessage(
                    context.l10n,
                    mutation.message ?? 'Could not save settings.',
                  ),
                ),
              ),
            );
          }
        },
        child: Scaffold(
          appBar: AppBar(title: Text(title)),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
                builder: (context, state) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Space.s2,
                    Space.s1,
                    Space.s2,
                    Space.s3,
                  ),
                  children: [
                    if (state.status == SecurityQueryStatus.error)
                      const SettingsLoadErrorCard(),
                    ...content(context, state),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

/// Inline retry card shown when the persisted settings could not be read.
class SettingsLoadErrorCard extends StatelessWidget {
  const SettingsLoadErrorCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s3),
      child: Card(
        color: Theme.of(context).colorScheme.errorContainer,
        child: ListTile(
          leading: Icon(
            LucideIcons.triangleAlert,
            color: Theme.of(context).colorScheme.onErrorContainer,
          ),
          title: Text(l10n.couldNotLoadSecurity),
          trailing: TextButton(
            onPressed: () => context.read<SecurityQueryBloc>().add(
              const SecurityQueryEvent.load(),
            ),
            child: Text(l10n.retry),
          ),
        ),
      ),
    );
  }
}
