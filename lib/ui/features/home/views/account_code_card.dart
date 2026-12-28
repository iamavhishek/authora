import 'dart:async';

import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/domain/models/generated_code.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_state.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/ui/core/account_service_icon.dart';
import 'package:authora/ui/core/design/app_countdown.dart';
import 'package:authora/ui/core/design/app_spinner.dart';
import 'package:authora/ui/features/home/views/account_code.dart';
import 'package:authora/ui/core/design/app_message.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Which of a card's codes was just copied.
enum _Copied { current, next }

class AccountCodeCard extends StatefulWidget {
  const AccountCodeCard({
    super.key,
    required this.item,
    required this.hideCode,
    required this.showNextCode,
    required this.tapToCopyEnabled,
    required this.showAccountName,
    this.onMore,
  });
  final GeneratedCode item;
  final bool hideCode;
  final bool showNextCode;
  final bool tapToCopyEnabled;
  final bool showAccountName;

  /// Opens the account's actions, from the visible button or a long press.
  final VoidCallback? onMore;

  @override
  State<AccountCodeCard> createState() => _AccountCodeCardState();
}

class _AccountCodeCardState extends State<AccountCodeCard> {
  static const _copiedFor = Duration(seconds: 4);

  _Copied? _copied;
  Timer? _copiedTimer;

  GeneratedCode get item => widget.item;
  bool get _isHotp => item.kind == 'hotp';
  bool get _isSteam => item.kind == 'steam';

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AccountCodeCard(
      :onMore,
      :tapToCopyEnabled,
      :showAccountName,
      :showNextCode,
      :hideCode,
    ) = widget;
    final generated = !_isHotp || item.code.isNotEmpty;
    final nextCode = showNextCode && !_isHotp && !_isSteam
        ? item.nextCode
        : null;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: tapToCopyEnabled ? _copyCode : null,
        onLongPress: onMore,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              // The icon buttons carry their own inset, so the right side needs
              // less to line up optically with the left.
              padding: const EdgeInsets.fromLTRB(Space.s2, 12, Space.s1 / 2, 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ConfiguredAccountServiceIcon(
                        issuer: item.issuer,
                        iconSlug: item.iconSlug,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Identity(
                          item: item,
                          showAccountName: showAccountName,
                        ),
                      ),
                      if (onMore != null)
                        IconButton(
                          tooltip: l10n.accountOptions(item.issuer),
                          onPressed: onMore,
                          icon: const Icon(LucideIcons.ellipsisVertical),
                        )
                      else
                        const SizedBox(width: 12),
                    ],
                  ),
                  if (generated)
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: Sizes.touchMin,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: AccountCode(
                              code: item.code,
                              kind: item.kind,
                              hidden: hideCode,
                              copiedLabel: _copied == _Copied.current
                                  ? l10n.codeCopied(item.issuer)
                                  : null,
                            ),
                          ),
                          if (item.secondsRemaining case final seconds?
                              when !_isHotp) ...[
                            const SizedBox(width: Space.s1),
                            AppCountdown(
                              seconds: seconds,
                              progress: item.progress ?? 1,
                            ),
                          ],
                          const SizedBox(width: 12),
                        ],
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.s1),
                      child: Text(
                        l10n.generateToReveal,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ),
                  if (_isHotp)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        0,
                        Space.s1,
                        12,
                        Space.s1,
                      ),
                      child: _HotpGenerateButton(item: item),
                    ),
                ],
              ),
            ),
            if (nextCode != null)
              NextCodeRow(
                label: l10n.nextLabel,
                code: nextCode,
                kind: item.kind,
                hidden: hideCode,
                copiedLabel: _copied == _Copied.next
                    ? l10n.codeCopied(item.issuer)
                    : null,
                onTap: tapToCopyEnabled ? () => _copyCode(_Copied.next) : null,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyCode([_Copied target = _Copied.current]) async {
    final value = switch (target) {
      _Copied.current => item.code,
      _Copied.next => item.nextCode ?? '',
    };
    if (value.isEmpty) return;
    // Copy never advances an HOTP counter: only the visible code is copied.
    try {
      await context.read<SecurityRepository>().copySensitiveCode(value);
      if (!mounted) return;
      _copiedTimer?.cancel();
      _copiedTimer = Timer(_copiedFor, () => setState(() => _copied = null));
      setState(() => _copied = target);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showMessage(context.l10n.codeCopyFailed);
    }
  }
}

/// Service, account and tags: everything needed to find the right card.
class _Identity extends StatelessWidget {
  const _Identity({required this.item, required this.showAccountName});

  final GeneratedCode item;
  final bool showAccountName;

  @override
  Widget build(BuildContext context) {
    final secondary = context.text.bodyMedium?.copyWith(
      color: context.colors.textSecondary,
    );
    final kind = switch (item.kind) {
      'hotp' => 'HOTP',
      'steam' => 'Steam',
      _ => null,
    };
    final details = <Widget>[
      if (showAccountName)
        Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: secondary,
        ),
      if (item.counter case final counter? when item.kind == 'hotp')
        Text(context.l10n.counterLabel(counter), style: secondary),
      // Time-based is the norm; only the exceptions are worth a label.
      if (kind != null) _Label(kind),
      for (final tag in item.tags) _Label(tag),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.issuer,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium,
        ),
        if (details.isNotEmpty)
          Wrap(
            spacing: Space.s1,
            runSpacing: Space.s1 / 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: details,
          ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.bgSubtle,
      borderRadius: BorderRadius.circular(Radii.sm / 2),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.labelSmall?.copyWith(
          color: context.colors.textSecondary,
        ),
      ),
    ),
  );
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
            icon: busy ? const AppSpinner() : const Icon(LucideIcons.refreshCw),
            label: Text(context.l10n.generateNextCode),
          );
        },
      );
}
