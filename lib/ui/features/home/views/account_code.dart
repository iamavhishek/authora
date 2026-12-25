import 'package:authora/design_system/tokens.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Groups digits in halves, the way people read them out and type them.
String _format(String code, {required String kind, required bool hidden}) {
  final value = hidden ? '•' * code.length : code;
  if (kind != 'totp' || value.isEmpty) return value;
  final middle = value.length ~/ 2;
  return '${value.substring(0, middle)} ${value.substring(middle)}';
}

/// The code to type now: the largest thing on the card.
///
/// Codes change instantly: an animated digit is a digit that cannot be read.
class AccountCode extends StatelessWidget {
  const AccountCode({
    super.key,
    required this.code,
    required this.kind,
    required this.hidden,
    this.copiedLabel,
  });

  final String code;
  final String kind;
  final bool hidden;

  /// Shows a tick beside the code; read out by screen readers.
  final String? copiedLabel;

  @override
  Widget build(BuildContext context) => _CodeWithTick(
    copiedLabel: copiedLabel,
    text: _format(code, kind: kind, hidden: hidden),
    style: AppType.code.copyWith(color: context.colors.textPrimary),
  );
}

/// A code and, after copying, a tick right where the person tapped.
class _CodeWithTick extends StatelessWidget {
  const _CodeWithTick({
    required this.text,
    required this.style,
    required this.copiedLabel,
  });

  final String text;
  final TextStyle style;
  final String? copiedLabel;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      Flexible(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(text, style: style),
        ),
      ),
      if (copiedLabel case final label?)
        Semantics(
          liveRegion: true,
          child: Icon(
            LucideIcons.check,
            color: context.scheme.primary,
            semanticLabel: label,
          ),
        ),
    ],
  );
}

/// The code that follows, on a line of its own under the card's main row.
///
/// The line keeps the current code uncluttered and makes the two copy targets
/// impossible to confuse: above it copies the current code, below it the next.
class NextCodeRow extends StatelessWidget {
  const NextCodeRow({
    super.key,
    required this.label,
    required this.code,
    required this.kind,
    required this.hidden,
    this.copiedLabel,
    this.onTap,
  });

  final String label;
  final String code;
  final String kind;
  final bool hidden;

  /// Shows a tick beside the code; read out by screen readers.
  final String? copiedLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    enabled: onTap != null,
    onTap: onTap,
    child: InkWell(
      key: const ValueKey('next-token'),
      excludeFromSemantics: true,
      // Consume disabled taps so the card cannot copy the current code.
      onTap: onTap ?? () {},
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.colors.border)),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Sizes.touchMin),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s2),
            child: Row(
              spacing: 12,
              children: [
                Text(
                  label,
                  style: context.text.labelSmall?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
                Expanded(
                  child: _CodeWithTick(
                    copiedLabel: copiedLabel,
                    text: _format(code, kind: kind, hidden: hidden),
                    style: AppType.code.copyWith(
                      fontSize: 16,
                      height: 1.5,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
