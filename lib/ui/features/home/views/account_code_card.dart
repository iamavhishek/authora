import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/domain/models/generated_code.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/features/home/views/account_token_pair.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
                                    item.secondsRemaining != null) ...[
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
                  if (_isHotp && item.code.isEmpty)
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

  Future<void> _copyCode(BuildContext context, {String? code}) async {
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
    if (value.isEmpty) return;
    // Copy never advances an HOTP counter: only the visible code is copied.
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<SecurityRepository>().copySensitiveCode(value);
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.codeCopied(item.issuer))));
    } catch (_) {
      if (!context.mounted) return;
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.codeCopyFailed)));
    }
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
