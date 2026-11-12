import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/domain/models/generated_code.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/core/bridged_reactive_form.dart';
import 'package:authora/ui/features/home/views/account_token_pair.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart'
    as legacy
    show InputDecoration, OutlineInputBorder;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:reactive_forms/reactive_forms.dart';

class AccountCodeCard extends StatelessWidget {
  const AccountCodeCard({
    super.key,
    required this.item,
    required this.hideCode,
    required this.showNextCode,
    required this.tapToCopyEnabled,
    required this.showAccountName,
    this.onLongPress,
  });
  final GeneratedCode item;
  final bool hideCode;
  final bool showNextCode;
  final bool tapToCopyEnabled;
  final bool showAccountName;
  final VoidCallback? onLongPress;

  bool get _isHotp => item.kind == 'hotp';
  bool get _isSteam => item.kind == 'steam';
  bool get _isLegacyPin => item.kind == 'motp' || item.kind == 'yaotp';
  bool get _isTimed => !_isHotp;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: .7)),
      ),
      elevation: 0,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          InkWell(
            onTap: tapToCopyEnabled ? () => _copyCode(context) : null,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConfiguredAccountServiceIcon(
                        issuer: item.issuer,
                        iconSlug: item.iconSlug,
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
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                _TypeBadge(kind: item.kind),
                                if (_isTimed &&
                                    item.secondsRemaining != null &&
                                    !item.pinRequired) ...[
                                  const SizedBox(width: 8),
                                  _CodeExpiry(seconds: item.secondsRemaining!),
                                ],
                              ],
                            ),
                            if (showAccountName) ...[
                              const SizedBox(height: 4),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                            if (_isHotp && item.counter != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.counterLabel(item.counter!),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (item.pinRequired)
                    _PinPrompt(accountId: item.accountId, kind: item.kind)
                  else if (_isHotp && item.code.isEmpty)
                    Text(context.l10n.generateToReveal)
                  else
                    AccountTokenPair(
                      code: item.code,
                      nextCode: item.nextCode,
                      kind: item.kind,
                      hideCode: hideCode,
                      showNextCode: showNextCode && !_isHotp && !_isSteam,
                      nextLabel: context.l10n.nextLabel,
                      onNextTap: tapToCopyEnabled && item.nextCode != null
                          ? () => _copyCode(context, code: item.nextCode)
                          : null,
                    ),
                  if (_isHotp) ...[
                    const SizedBox(height: 8),
                    _HotpGenerateButton(item: item),
                  ],
                  if (_isLegacyPin && !item.pinRequired) ...[
                    const SizedBox(height: 4),
                    _PinActions(accountId: item.accountId),
                  ],
                  if (item.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final tag in item.tags)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              tag,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: scheme.onSurfaceVariant),
                            ),
                          ),
                      ],
                    ),
                  ],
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
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(seconds: 1),
                      builder: (context, value, _) => FractionallySizedBox(
                        heightFactor: value,
                        widthFactor: 1,
                        child: ColoredBox(
                          color: (item.secondsRemaining ?? 30) <= 5
                              ? scheme.error
                              : scheme.primary,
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

  void _copyCode(BuildContext context, {String? code}) {
    final l10n = context.l10n;
    if (hideCode &&
        !context.read<SecurityQueryBloc>().state.copyWhenHiddenEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.showCodesInSettings),
        ),
      );
      return;
    }
    final value = code ?? item.code;
    if (item.pinRequired || value.isEmpty) return;
    // Copy never advances an HOTP counter: only the visible code is copied.
    context.read<SecurityMutationBloc>().add(
      SecurityMutationEvent.copySensitiveCode(value),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.codeCopied(item.issuer))),
    );
  }
}

class _CodeExpiry extends StatelessWidget {
  const _CodeExpiry({required this.seconds});
  final int seconds;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = seconds <= 5 ? colors.error : colors.onSurfaceVariant;
    return Semantics(
      label: context.l10n.codeExpiresIn(seconds),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.timer, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            context.l10n.secondsShort(seconds),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: color,
            ),
          ),
        ],
      ),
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
                : const Icon(LucideIcons.refreshCw, size: 18),
            label: Text(context.l10n.generateNextCode),
          );
        },
      );
}

class _PinActions extends StatelessWidget {
  const _PinActions({required this.accountId});
  final String accountId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          onPressed: () => context.read<AuthenticatorQueryBloc>().add(
            AuthenticatorQueryEvent.clearPin(accountId),
          ),
          icon: const Icon(LucideIcons.lockKeyhole, size: 16),
          label: Text(l10n.forgetPin),
        ),
        TextButton.icon(
          onPressed: () => _confirmRemoveSavedPin(context),
          icon: const Icon(LucideIcons.trash2, size: 16),
          label: Text(l10n.removeSavedPin),
        ),
      ],
    );
  }

  Future<void> _confirmRemoveSavedPin(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.removeSavedPinTitle),
        content: Text(
          dialogContext.l10n.removeSavedPinBody,
        ),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => dialogContext.pop(true),
            child: Text(dialogContext.l10n.remove),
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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BridgedReactiveForm(
      formGroup: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.enterPinToReveal,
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
                    ValidationMessage.required: (_) => l10n.enterPinRequired,
                    'pattern': (_) => l10n.digitsOnly,
                    'minLength': (_) => l10n.atLeast4Digits,
                    'maxLength': (_) => l10n.atMost16Digits,
                  },
                  decoration: legacy.InputDecoration(
                    hintText: l10n.pinHint,
                    isDense: true,
                    border: const legacy.OutlineInputBorder(),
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
                  child: Text(l10n.reveal),
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () => _offerSavePin(context),
            child: Text(l10n.savePinInVault),
          ),
        ],
      ),
    );
  }

  Future<void> _offerSavePin(BuildContext context) async {
    final pinControl = form.control('pin');
    final pin = (pinControl.value as String?)?.trim() ?? '';
    if (pin.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.enterPinFirst)),
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(dialogContext.l10n.savePinTitle),
        content: Text(
          dialogContext.l10n.savePinBody,
        ),
        actions: [
          TextButton(
            onPressed: () => dialogContext.pop(false),
            child: Text(dialogContext.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => dialogContext.pop(true),
            child: Text(dialogContext.l10n.savePin),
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
