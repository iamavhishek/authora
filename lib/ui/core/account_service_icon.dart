import 'package:flutter/material.dart';
import 'package:simple_icons/simple_icons.dart';

class AccountServiceIcon extends StatelessWidget {
  const AccountServiceIcon({super.key, required this.issuer});

  final String issuer;

  static final _separators = RegExp(r'[^a-z0-9]');
  static const _aliases = {
    'gmail': 'google',
    'googlemail': 'google',
    'googleaccount': 'google',
    'githubcom': 'github',
    'gitlabcom': 'gitlab',
    'protonmail': 'proton',
    'aws': 'amazonwebservices',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final normalized = issuer.toLowerCase().replaceAll(_separators, '');
    final name = _aliases[normalized] ?? normalized;
    final slug = SimpleIcons.values.containsKey(name)
        ? name
        : SimpleIcons.values.containsKey('n$name')
        ? 'n$name'
        : '${name}icon';
    final icon = name.isEmpty ? null : SimpleIcons.values[slug];
    final background = theme.cardTheme.color ?? scheme.surface;
    final brandColor = SimpleIconColors.values[slug] ?? scheme.onSurface;
    final brandLuminance = brandColor.computeLuminance();
    final backgroundLuminance = background.computeLuminance();
    final contrast = brandLuminance > backgroundLuminance
        ? (brandLuminance + .05) / (backgroundLuminance + .05)
        : (backgroundLuminance + .05) / (brandLuminance + .05);

    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: icon == null ? scheme.primaryContainer : background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: icon == null
          ? Text(
              issuer.trim().isEmpty
                  ? '?'
                  : issuer.trim().characters.first.toUpperCase(),
              style: TextStyle(
                color: scheme.onPrimaryContainer,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            )
          : Icon(
              icon,
              size: 26,
              color: contrast >= 3 ? brandColor : scheme.onSurface,
              semanticLabel: issuer,
            ),
    );
  }
}
