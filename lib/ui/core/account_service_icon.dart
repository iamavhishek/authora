import 'package:flutter_svg/flutter_svg.dart';
import 'package:auth_app/data/services/service_icon_loader.dart';
import 'package:flutter/material.dart';
import 'package:auth_app/ui/core/the_svg_icon_catalog.dart';

class AccountServiceIcon extends StatelessWidget {
  const AccountServiceIcon({
    super.key,
    required this.issuer,
    this.iconSlug = '',
  });

  final String issuer;
  final String iconSlug;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final imageUrl = TheSvgIconCatalog.imageUrl(
      issuer,
      iconSlug,
      theme.brightness,
    );
    Widget fallback() => Text(
      issuer.trim().isEmpty
          ? '?'
          : issuer.trim().characters.first.toUpperCase(),
      style: TextStyle(
        color: scheme.onPrimaryContainer,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    );
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: imageUrl == null ? scheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: imageUrl == null
          ? fallback()
          : FutureBuilder<String?>(
              key: ValueKey('service-icon-$imageUrl'),
              future: ServiceIconLoader.load(imageUrl),
              builder: (context, snapshot) => snapshot.data == null
                  ? fallback()
                  : SvgPicture.string(
                      snapshot.data!,
                      width: 28,
                      height: 28,
                      theme: SvgTheme(currentColor: scheme.onSurface),
                      semanticsLabel: issuer,
                      errorBuilder: (_, _, _) => fallback(),
                    ),
            ),
    );
  }
}
