import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/domain/models/auth_code.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/ui/features/add_account/views/add_account_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final hideCodes = context.select(
      (SecurityQueryBloc bloc) => bloc.state.hideCodes,
    );
    return BlocListener<AuthenticatorMutationBloc, AuthenticatorMutationState>(
      listener: (context, mutation) {
        if (mutation.status == AuthenticatorMutationStatus.success) {
          context.read<AuthenticatorQueryBloc>().add(
            const AuthenticatorQueryEvent.refresh(),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(mutation.message ?? 'Changes saved.')),
          );
        } else if (mutation.status == AuthenticatorMutationStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(mutation.message ?? 'Could not update account.'),
            ),
          );
        }
      },
      child: BlocBuilder<AuthenticatorQueryBloc, AuthenticatorQueryState>(
        builder: (context, state) => Scaffold(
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
                const Text('Authly'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Settings',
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
                      Text(
                        'Verification codes',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.4,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap a code to copy it',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        onChanged: (value) => context
                            .read<AuthenticatorQueryBloc>()
                            .add(AuthenticatorQueryEvent.search(value)),
                        decoration: const InputDecoration(
                          hintText: 'Search accounts',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: state.codes.isEmpty
                            ? _EmptyState(onAdd: () => _showAdd(context))
                            : ListView.separated(
                                itemCount: state.codes.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) => _CodeCard(
                                  item: state.codes[index],
                                  progress: state.progress,
                                  hideCode: hideCodes,
                                  onDelete: () => context
                                      .read<AuthenticatorMutationBloc>()
                                      .add(
                                        AuthenticatorMutationEvent.remove(
                                          state.codes[index].account.id,
                                        ),
                                      ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAdd(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add account'),
          ),
        ),
      ),
    );
  }

  void _showAdd(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider.value(
      value: context.read<AuthenticatorMutationBloc>(),
      child: const AddAccountSheet(),
    ),
  );
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({
    required this.item,
    required this.progress,
    required this.hideCode,
    required this.onDelete,
  });
  final AuthCode item;
  final double progress;
  final bool hideCode;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final code = item.code;
    final split = hideCode
        ? '${List.filled(code.length ~/ 2, '#').join()} ${List.filled(code.length - code.length ~/ 2, '#').join()}'
        : '${code.substring(0, code.length ~/ 2)} ${code.substring(code.length ~/ 2)}';
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(),
      child: Stack(
        children: [
          InkWell(
            borderRadius: BorderRadius.zero,
            onTap: () async {
              if (hideCode) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Show verification codes in Settings to copy.',
                    ),
                  ),
                );
                return;
              }
              await Clipboard.setData(ClipboardData(text: code));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${item.account.issuer} code copied')),
                );
              }
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      item.account.issuer.characters.first.toUpperCase(),
                      style: TextStyle(
                        color: scheme.onPrimaryContainer,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.account.issuer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          split,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.account.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<void>(
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        onTap: onDelete,
                        child: const Text('Move to Trash'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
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
                    tween: Tween(end: progress),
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
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: const Icon(Icons.password_rounded, size: 40),
          ),
          const SizedBox(height: 24),
          const Text(
            'No accounts yet',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          const Text(
            'Scan a QR code or enter a setup key\nto create rotating verification codes.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Add your first account'),
          ),
        ],
      ),
    ),
  );
}
