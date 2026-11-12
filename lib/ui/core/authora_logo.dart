import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The Authora brand mark, tinted to match the active app theme.
class AuthoraLogo extends StatelessWidget {
  const AuthoraLogo({super.key, this.size = 36, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/branding/authora-logo.svg',
    width: size,
    height: size,
    colorFilter: ColorFilter.mode(
      color ?? Theme.of(context).colorScheme.primary,
      BlendMode.srcIn,
    ),
    excludeFromSemantics: true,
  );
}
