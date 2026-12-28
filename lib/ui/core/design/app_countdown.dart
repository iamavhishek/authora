import 'dart:math' as math;

import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Time left before a code changes: a small ring with the seconds beside it.
///
/// It stays neutral while there is time and turns red for the last five
/// seconds, the only moment it changes what the person should do (wait for the
/// next code). The number keeps that readable without color.
class AppCountdown extends StatelessWidget {
  const AppCountdown({
    super.key,
    required this.seconds,
    required this.progress,
  });

  final int seconds;
  final double progress;

  static const int _expiringSeconds = 5;

  /// Room for the widest number, so the ring never moves as digits change.
  /// The font has no equal-width digits: "1" is narrower than "0".
  double _reservedWidth(BuildContext context, TextStyle? style) {
    final digits = math.max(2, '$seconds'.length);
    final sample = context.l10n.secondsShort(seconds);
    final painter = TextPainter(
      text: TextSpan(
        // One line per digit ("00s", "11s", ...): the longest sets the width.
        text: [
          for (var digit = 0; digit <= 9; digit++)
            sample.replaceFirst('$seconds', '$digit' * digits),
        ].join('\n'),
        style: style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final color = seconds <= _expiringSeconds
        ? context.scheme.error
        : context.colors.textSecondary;
    final style = DefaultTextStyle.of(context).style.merge(
      context.text.labelMedium?.copyWith(color: color),
    );
    return Semantics(
      label: context.l10n.codeExpiresIn(seconds),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.s1 / 2,
        children: [
          SizedBox.square(
            dimension: Sizes.iconSm,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress.clamp(0, 1)),
              duration: context.reduceMotion
                  ? Duration.zero
                  : const Duration(seconds: 1),
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: 2,
                color: color,
                backgroundColor: context.colors.border,
              ),
            ),
          ),
          SizedBox(
            width: _reservedWidth(context, style),
            child: Text(
              context.l10n.secondsShort(seconds),
              maxLines: 1,
              softWrap: false,
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
