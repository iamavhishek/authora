import 'package:authora/data/services/service_icon_loader.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/the_svg_icon_catalog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AccountServiceIcon extends StatelessWidget {
  const AccountServiceIcon({
    super.key,
    required this.issuer,
    this.iconSlug = '',
    this.onlineEnabled = false,
  });

  final String issuer;
  final String iconSlug;
  final bool onlineEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final imageUrl = onlineEnabled
        ? TheSvgIconCatalog.imageUrl(
            issuer,
            iconSlug,
            theme.brightness,
          )
        : null;
    Widget fallback() => Text(
      issuer.trim().isEmpty
          ? '?'
          : issuer.trim().characters.first.toUpperCase(),
      style: theme.textTheme.titleMedium?.copyWith(
        color: scheme.onSurface,
      ),
    );
    return Container(
      width: Sizes.controlMd,
      height: Sizes.controlMd,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: imageUrl == null
            ? scheme.surfaceContainerHigh
            : Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.sm),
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

/// Applies the saved opt-in consistently to every account icon surface.
class ConfiguredAccountServiceIcon extends StatelessWidget {
  const ConfiguredAccountServiceIcon({
    super.key,
    required this.issuer,
    this.iconSlug = '',
  });
  final String issuer;
  final String iconSlug;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<SecurityQueryBloc, SecurityQueryState, bool>(
        selector: (state) => state.onlineIconsEnabled,
        builder: (context, enabled) => AccountServiceIcon(
          issuer: issuer,
          iconSlug: iconSlug,
          onlineEnabled: enabled,
        ),
      );
}
