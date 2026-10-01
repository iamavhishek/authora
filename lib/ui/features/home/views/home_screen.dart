import 'dart:math' as math;

import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/domain/models/generated_code.dart';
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
import 'package:reactive_forms/reactive_forms.dart';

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
                                  hideCode: hideCodes,
                                  showNextCode: showNextCode,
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
    required this.hideCode,
    required this.showNextCode,
  });
  final GeneratedCode item;
  final bool hideCode;
  final bool showNextCode;

  bool get _isHotp => item.kind == 'hotp';
  bool get _isSteam => item.kind == 'steam';
  bool get _isLegacyPin => item.kind == 'motp' || item.kind == 'yaotp';
  bool get _isTimed => !_isHotp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(),
      child: Stack(
        children: [
          InkWell(
            borderRadius: BorderRadius.zero,
            onTap: () => _copyCode(context),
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
                      item.issuer.characters.first.toUpperCase(),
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
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.issuer,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            _TypeBadge(kind: item.kind),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (item.pinRequired)
                          _PinPrompt(accountId: item.accountId, kind: item.kind)
                        else if (_isHotp && item.code.isEmpty)
                          const Text('Generate a code to reveal it')
                        else
                          _CodeWheel(
                            item: item,
                            hideCode: hideCode,
                            showNextCode: showNextCode && !_isHotp && !_isSteam,
                          ),
                        const SizedBox(height: 2),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_isHotp && item.counter != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            'Counter ${item.counter}',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                          ),
                        ],
                        if (_isHotp) ...[
                          const SizedBox(height: 8),
                          _HotpGenerateButton(item: item),
                        ],
                        if (_isLegacyPin && !item.pinRequired) ...[
                          const SizedBox(height: 4),
                          _PinActions(accountId: item.accountId),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _CardMenu(item: item),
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

  void _copyCode(BuildContext context) {
    if (hideCode) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Show verification codes in Settings to copy.'),
        ),
      );
      return;
    }
    if (item.pinRequired || item.code.isEmpty) return;
    // Copy never advances an HOTP counter: only the visible code is copied.
    context.read<SecurityMutationBloc>().add(
      SecurityMutationEvent.copySensitiveCode(item.code),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.issuer} code copied')),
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
            label: const Text('Generate next code'),
          );
        },
      );
}

class _PinActions extends StatelessWidget {
  const _PinActions({required this.accountId});
  final String accountId;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      TextButton.icon(
        onPressed: () => context.read<AuthenticatorQueryBloc>().add(
          AuthenticatorQueryEvent.clearPin(accountId),
        ),
        icon: const Icon(Icons.lock_outline_rounded, size: 16),
        label: const Text('Forget PIN'),
      ),
      TextButton.icon(
        onPressed: () => _confirmRemoveSavedPin(context),
        icon: const Icon(Icons.delete_outline_rounded, size: 16),
        label: const Text('Remove saved PIN'),
      ),
    ],
  );

  Future<void> _confirmRemoveSavedPin(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove saved PIN?'),
        content: const Text(
          'The app will ask for the PIN each time instead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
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
  Widget build(BuildContext context) => ReactiveForm(
    formGroup: form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Enter PIN to reveal the code',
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
                  ValidationMessage.required: (_) => 'Enter the PIN',
                  'pattern': (_) => 'Digits only',
                  'minLength': (_) => 'At least 4 digits',
                  'maxLength': (_) => 'At most 16 digits',
                },
                decoration: const InputDecoration(
                  hintText: 'PIN',
                  isDense: true,
                  border: OutlineInputBorder(),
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
                child: const Text('Reveal'),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: () => _offerSavePin(context),
          child: const Text('Save PIN in encrypted vault'),
        ),
      ],
    ),
  );

  Future<void> _offerSavePin(BuildContext context) async {
    final pinControl = form.control('pin');
    final pin = (pinControl.value as String?)?.trim() ?? '';
    if (pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the PIN first.')),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Save this PIN?'),
        content: const Text(
          'Anyone holding the unlocked vault will then be able to generate '
          'codes without knowing the PIN. The PIN is kept only inside the '
          'encrypted vault. You will authenticate with your device first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save PIN'),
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

class _CardMenu extends StatelessWidget {
  const _CardMenu({required this.item});
  final GeneratedCode item;

  @override
  Widget build(BuildContext context) => PopupMenuButton<void>(
    itemBuilder: (_) => [
      if (item.kind == 'hotp')
        PopupMenuItem(
          onTap: () => _showResyncDialog(context),
          child: const Text('Resync counter…'),
        ),
      PopupMenuItem(
        onTap: () => context.read<AuthenticatorMutationBloc>().add(
          AuthenticatorMutationEvent.remove(item.accountId),
        ),
        child: const Text('Move to Trash'),
      ),
    ],
  );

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
      title: const Text('Resync counter'),
      content: ReactiveForm(
        formGroup: form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.currentCounter == null
                  ? 'Enter the next counter value from your provider.'
                  : 'Current counter: ${widget.currentCounter}. Enter a higher value to skip ahead.',
            ),
            const SizedBox(height: 12),
            ReactiveTextField<String>(
              formControlName: 'counter',
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Counter',
                border: OutlineInputBorder(),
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
                const Expanded(
                  child: Text(
                    'Allow moving backwards (replay risk — requires device authentication)',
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
          child: const Text('Cancel'),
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
                    child: const Text('Save'),
                  ),
                ),
          ),
        ),
      ],
    ),
  );
}

class _CodeWheel extends StatefulWidget {
  const _CodeWheel({
    required this.item,
    required this.hideCode,
    required this.showNextCode,
  });

  final GeneratedCode item;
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
    _followingCode = widget.item.nextCode ?? widget.item.code;
  }

  @override
  void didUpdateWidget(covariant _CodeWheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.code == widget.item.code) return;
    _outgoingCode = oldWidget.item.code;
    _incomingCode = widget.item.code;
    _followingCode = widget.item.nextCode ?? widget.item.code;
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
    if (value.isEmpty) return value;
    final visible = widget.hideCode ? '#' * value.length : value;
    // Steam's five-character codes and hex/letter outputs are never grouped.
    if (widget.item.kind != 'totp') return visible;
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

    if (!widget.showNextCode || widget.item.nextCode == null) {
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
