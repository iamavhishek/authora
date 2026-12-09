import 'dart:math' as math;

import 'package:authora/ui/core/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/widget_previews.dart';

class AccountTokenPair extends StatefulWidget {
  const AccountTokenPair({
    super.key,
    required this.code,
    this.nextCode,
    required this.kind,
    required this.hideCode,
    required this.showNextCode,
    this.nextLabel = 'NEXT',
    this.onNextTap,
  });
  final String code;
  final String? nextCode;
  final String kind;
  final bool hideCode;
  final bool showNextCode;
  final String nextLabel;
  final VoidCallback? onNextTap;
  @override
  State<AccountTokenPair> createState() => _AccountTokenPairState();
}

class _AccountTokenPairState extends State<AccountTokenPair>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late String _outgoing;
  @override
  void initState() {
    super.initState();
    _outgoing = widget.code;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 440),
      value: 1,
    );
  }

  @override
  void didUpdateWidget(covariant AccountTokenPair oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.code != widget.code) {
      _outgoing = oldWidget.code;
      if (widget.showNextCode &&
          widget.nextCode != null &&
          !widget.hideCode &&
          !MediaQuery.disableAnimationsOf(context)) {
        _controller.forward(from: 0);
      } else {
        _controller.value = 1;
      }
    } else if (oldWidget.hideCode != widget.hideCode ||
        oldWidget.showNextCode != widget.showNextCode) {
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _format(String code) {
    final value = widget.hideCode ? '#' * code.length : code;
    if (widget.kind != 'totp' || value.isEmpty) return value;
    final middle = value.length ~/ 2;
    return '${value.substring(0, middle)} ${value.substring(middle)}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final next = widget.showNextCode && widget.nextCode != null;
    final currentStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.2,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: colors.onSurface,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = math.max(
          48.0,
          MediaQuery.textScalerOf(context).scale(32) * 1.4,
        );
        final nextWidth = next ? constraints.maxWidth * .35 : 0.0;
        final currentWidth = constraints.maxWidth - nextWidth - (next ? 12 : 0);
        return SizedBox(
          height: height,
          child: ClipRect(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final movement = Curves.easeOutCubic.transform(
                  _controller.value,
                );
                Widget current(
                  String code,
                  double offset,
                  double angle,
                  double opacity,
                  TextStyle style,
                ) => Positioned(
                  left: offset,
                  top: 0,
                  width: currentWidth,
                  height: height,
                  child: Opacity(
                    opacity: opacity.clamp(0, 1),
                    child: Transform(
                      alignment: Alignment.centerLeft,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, .002)
                        ..rotateY(angle),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(_format(code), style: style),
                        ),
                      ),
                    ),
                  ),
                );
                return Stack(
                  children: [
                    if (movement < 1)
                      current(
                        _outgoing,
                        -currentWidth * .2 * movement,
                        -math.pi * .25 * movement,
                        1 - movement,
                        currentStyle,
                      ),
                    current(
                      widget.code,
                      (currentWidth + 12) * (1 - movement),
                      math.pi * .25 * (1 - movement),
                      movement,
                      TextStyle.lerp(
                        currentStyle.copyWith(fontSize: 20),
                        currentStyle,
                        movement,
                      )!,
                    ),
                    if (next)
                      Positioned(
                        right: 0,
                        top: 0,
                        width: nextWidth,
                        height: height,
                        child: Semantics(
                          container: true,
                          button: true,
                          enabled: widget.onNextTap != null,
                          onTap: widget.onNextTap,
                          child: GestureDetector(
                            key: const ValueKey('next-token'),
                            behavior: HitTestBehavior.opaque,
                            excludeFromSemantics: true,
                            // Consume disabled taps so the card cannot copy current.
                            onTap: widget.onNextTap ?? () {},
                            child: Opacity(
                              opacity: movement,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    widget.nextLabel,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                          letterSpacing: .8,
                                        ),
                                  ),
                                  const SizedBox(height: 4),
                                  Flexible(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        _format(widget.nextCode!),
                                        style: currentStyle.copyWith(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w500,
                                          color: colors.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

@Preview(
  name: 'Current and next · light',
  group: 'Account card',
  size: Size(340, 120),
)
Widget accountTokenPairLightPreview() => MaterialApp(
  theme: AppTheme.light('emerald'),
  home: const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: AccountTokenPair(
        code: '482913',
        nextCode: '739204',
        kind: 'totp',
        hideCode: false,
        showNextCode: true,
      ),
    ),
  ),
);

@Preview(
  name: 'Current and next · dark',
  group: 'Account card',
  size: Size(340, 120),
)
Widget accountTokenPairDarkPreview() => MaterialApp(
  theme: AppTheme.dark('violet'),
  home: const Scaffold(
    body: Padding(
      padding: EdgeInsets.all(16),
      child: AccountTokenPair(
        code: '482913',
        nextCode: '739204',
        kind: 'totp',
        hideCode: false,
        showNextCode: true,
      ),
    ),
  ),
);
