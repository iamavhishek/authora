import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Tokn brand mark, tinted to match the active app theme.
class ToknLogo extends StatelessWidget {
  const ToknLogo({super.key, this.size = 36, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/branding/tokn-logo.svg',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(
      color ?? Theme.of(context).colorScheme.primary,
      BlendMode.srcIn,
    ),
    excludeFromSemantics: true,
  );
}
