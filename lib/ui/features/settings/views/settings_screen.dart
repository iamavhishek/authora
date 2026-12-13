import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

/// Settings hub: every section lives on its own page, this screen only
/// routes to them.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
            builder: (context, state) => ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.s2,
                Space.s1,
                Space.s2,
                Space.s3,
              ),
              children: [
                if (state.status == SecurityQueryStatus.error)
                  const SettingsLoadErrorCard(),
                _VaultStatusCard(appLockOn: state.biometricUnlockEnabled),
                const SizedBox(height: Space.s3),
                AppSectionHeader(l10n.settingsGroupProtection),
                AppGroup(
                  children: [
                    _SettingsDestination(
                      icon: LucideIcons.shieldCheck,
                      color: scheme.primary,
                      title: l10n.securitySection,
                      subtitle: l10n.settingsSecuritySubtitle,
                      route: RouteNames.securitySettings,
                    ),
                    _SettingsDestination(
                      icon: LucideIcons.eyeOff,
                      color: scheme.tertiary,
                      title: l10n.privacySection,
                      subtitle: l10n.settingsPrivacySubtitle,
                      route: RouteNames.privacySettings,
                    ),
                    _SettingsDestination(
                      icon: LucideIcons.keyRound,
                      color: scheme.secondary,
                      title: l10n.codesDisplaySection,
                      subtitle: l10n.settingsCodesDisplaySubtitle,
                      route: RouteNames.codesDisplaySettings,
                    ),
                  ],
                ),
                const SizedBox(height: Space.s3),
                AppSectionHeader(l10n.settingsGroupPersonalize),
                AppGroup(
                  children: [
                    _SettingsDestination(
                      icon: LucideIcons.palette,
                      color: scheme.primary,
                      title: l10n.appearanceSection,
                      subtitle: l10n.settingsAppearanceSubtitle,
                      route: RouteNames.appearanceSettings,
                    ),
                    _SettingsDestination(
                      icon: LucideIcons.languages,
                      color: scheme.secondary,
                      title: l10n.languageSection,
                      subtitle: l10n.appLanguageSubtitle,
                      route: RouteNames.languageSettings,
                    ),
                  ],
                ),
                const SizedBox(height: Space.s3),
                AppSectionHeader(l10n.settingsGroupDataInfo),
                AppGroup(
                  children: [
                    _SettingsDestination(
                      icon: LucideIcons.database,
                      color: scheme.tertiary,
                      title: l10n.dataSection,
                      subtitle: l10n.settingsDataSubtitle,
                      route: RouteNames.dataSettings,
                    ),
                    _SettingsDestination(
                      icon: LucideIcons.info,
                      color: scheme.primary,
                      title: l10n.aboutSection,
                      subtitle: l10n.settingsAboutSubtitle,
                      route: RouteNames.aboutSettings,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsDestination extends StatelessWidget {
  const _SettingsDestination({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.route,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String route;

  @override
  Widget build(BuildContext context) => AppTile.navigation(
    icon: icon,
    color: color,
    title: title,
    subtitle: subtitle,
    onTap: () => context.pushNamed(route),
  );
}

/// Status summary at the top of the settings hub.
class _VaultStatusCard extends StatelessWidget {
  const _VaultStatusCard({required this.appLockOn});

  final bool appLockOn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color.alphaBlend(
            scheme.primary.withValues(alpha: .12),
            scheme.surface,
          ),
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Space.s2),
          child: Row(
            spacing: Space.s2,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(Radii.sm),
                ),
                child: SizedBox.square(
                  dimension: Sizes.controlLg,
                  child: Icon(
                    LucideIcons.shieldCheck,
                    color: scheme.onPrimary,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.localEncryptedStorage,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      appLockOn ? l10n.appLockOn : l10n.appLockOff,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
