import 'dart:math' as math;

import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/domain/models/auth_code.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:auth_app/presentation/authenticator/bloc/query/authenticator_query_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/ui/features/add_account/views/add_account_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final hideCodes = context.select(
      (SecurityQueryBloc bloc) => bloc.state.hideCodes,
    );
    final showNextCode = context.select(
      (SecurityQueryBloc bloc) => bloc.state.showNextCode,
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
                const Text('Tokn'),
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
                                  showNextCode: showNextCode,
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
          floatingActionButton: state.codes.isEmpty
              ? null
              : FloatingActionButton.extended(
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
    required this.showNextCode,
    required this.onDelete,
  });
  final AuthCode item;
  final double progress;
  final bool hideCode;
  final bool showNextCode;
  final VoidCallback onDelete;
  @override
  Widget build(BuildContext context) {
    final code = item.code;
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
              context.read<SecurityMutationBloc>().add(
                SecurityMutationEvent.copySensitiveCode(code),
              );
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${item.account.issuer} code copied')),
              );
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
                        _CodeWheel(
                          item: item,
                          hideCode: hideCode,
                          showNextCode: showNextCode,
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

class _CodeWheel extends StatefulWidget {
  const _CodeWheel({
    required this.item,
    required this.hideCode,
    required this.showNextCode,
  });

  final AuthCode item;
  final bool hideCode;
  final bool showNextCode;

  @override
  State<_CodeWheel> createState() => _CodeWheelState();
}

class _CodeWheelState extends State<_CodeWheel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late String _outgoingCode;
  late String _incomingCode;
  late String _followingCode;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
      value: 1,
    );
    _outgoingCode = widget.item.code;
    _incomingCode = widget.item.code;
    _followingCode = widget.item.nextCode;
  }

  @override
  void didUpdateWidget(covariant _CodeWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.code == widget.item.code) return;
    _outgoingCode = oldWidget.item.code;
    _incomingCode = widget.item.code;
    _followingCode = widget.item.nextCode;
    if (widget.showNextCode) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _format(String value) {
    final visible = widget.hideCode ? '#' * value.length : value;
    final middle = visible.length ~/ 2;
    return '${visible.substring(0, middle)} ${visible.substring(middle)}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: 26,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.5,
      color: scheme.onSurface,
    );
    final nextStyle = currentStyle.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      letterSpacing: 1.2,
      color: scheme.onSurfaceVariant,
    );

    if (!widget.showNextCode) {
      return Text(_format(widget.item.code), style: currentStyle);
    }

    return SizedBox(
      height: 72,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final movement = Curves.easeInOutCubic.transform(
              _controller.value,
            );
            return Stack(
              children: [
                _RollingCode(
                  code: _format(_outgoingCode),
                  top: -44 * movement,
                  angle: -math.pi * .38 * movement,
                  opacity: 1 - movement,
                  style: currentStyle,
                ),
                _RollingCode(
                  code: _format(_incomingCode),
                  top: 44 * (1 - movement),
                  angle: math.pi * .38 * (1 - movement),
                  opacity: 1,
                  style: TextStyle.lerp(nextStyle, currentStyle, movement)!,
                  labelOpacity: 1 - movement,
                ),
                _RollingCode(
                  code: _format(_followingCode),
                  top: 44 + (44 * (1 - movement)),
                  angle: math.pi * .22 * (1 - movement),
                  opacity: movement,
                  style: nextStyle,
                  labelOpacity: movement,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RollingCode extends StatelessWidget {
  const _RollingCode({
    required this.code,
    required this.top,
    required this.angle,
    required this.opacity,
    required this.style,
    this.labelOpacity = 0,
  });

  final String code;
  final double top;
  final double angle;
  final double opacity;
  final TextStyle style;
  final double labelOpacity;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0, top),
    child: Transform(
      alignment: Alignment.centerLeft,
      transform: Matrix4.identity()
        ..setEntry(3, 2, .002)
        ..rotateX(angle),
      child: Opacity(
        opacity: opacity.clamp(0, 1),
        child: Row(
          children: [
            if (labelOpacity > 0) ...[
              Opacity(
                opacity: labelOpacity.clamp(0, 1),
                child: Text(
                  'NEXT',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .8,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Text(code, style: style),
          ],
        ),
      ),
    ),
  );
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
