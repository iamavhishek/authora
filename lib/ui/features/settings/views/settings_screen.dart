import 'package:authora/core/app_version.dart';
import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
import 'package:authora/data/services/security_service.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/design/app_action_sheet.dart';
import 'package:authora/ui/core/design/app_banner.dart';
import 'package:authora/ui/core/design/app_page.dart';
import 'package:authora/ui/core/design/app_section.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/online_icons_toggle.dart';
import 'package:authora/ui/features/security/views/biometric_setting.dart';
import 'package:authora/ui/features/security/views/device_lock_builder.dart';
import 'package:authora/ui/features/security/views/device_lock_notice.dart';
import 'package:authora/ui/features/security/views/security_protection_confirmation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:authora/ui/core/design/app_message.dart';
import 'package:material_ui/material_ui.dart';

/// Every setting on one page.
///
/// There are about a dozen, so sub-pages would only hide them: a switch shows
/// its state and changes it in place. Sections are ordered by what a wrong
/// value costs: protection first, then how codes behave, then housekeeping,
/// preferences and information.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocListener<SecurityMutationBloc, SecurityMutationState>(
        listener: _showResult,
        child: AppPage(
          title: context.l10n.settingsTitle,
          child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
            builder: (context, state) => AppPageList(
              children: [
                if (state.status == SecurityQueryStatus.error)
                  const _LoadError(),
                _SecuritySection(state: state),
                _CodesSection(state: state),
                const _AccountsSection(),
                _GeneralSection(state: state),
                const _AboutSection(),
              ],
            ),
          ),
        ),
      );

  void _showResult(BuildContext context, SecurityMutationState mutation) {
    // This tab stays alive behind the others, which report their own changes.
    if (!TickerMode.getValuesNotifier(context).value.enabled) return;
    final failed = mutation.status == SecurityMutationStatus.failure;
    if (!failed && mutation.status != SecurityMutationStatus.success) return;
    final message =
        mutation.message ?? (failed ? 'Could not save settings.' : null);
    if (message == null) return;
    ScaffoldMessenger.of(context)
        .showMessage(localizeMessage(context.l10n, message));
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError();

  @override
  Widget build(BuildContext context) => AppBanner(
    tone: AppBannerTone.danger,
    message: context.l10n.couldNotLoadSecurity,
    action: TextButton(
      onPressed: () => context.read<SecurityQueryBloc>().add(
        const SecurityQueryEvent.load(),
      ),
      child: Text(context.l10n.retry),
    ),
  );
}

/// Who can open Authora, and what others can see of it.
class _SecuritySection extends StatelessWidget {
  const _SecuritySection({required this.state});

  final SecurityQueryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DeviceLockBuilder(
      builder: (context, hasDeviceLock) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSection(
            title: l10n.securityPrivacySection,
            children: [
              // Without a screen lock there is nothing to unlock with, so hide
              // the row (unless already on, so it can still be turned off).
              if (hasDeviceLock || state.biometricUnlockEnabled)
                const BiometricSetting(),
              AppTile.toggle(
                icon: LucideIcons.eyeOff,
                title: l10n.screenPrivacy,
                subtitle: localizedScreenPrivacyDescription(l10n),
                value: state.screenPrivacyEnabled,
                onChanged: !SecurityService.supportsScreenPrivacy
                    ? null
                    : (value) => changeSecurityProtection(
                        context,
                        protection: SecurityProtection.screenPrivacy,
                        enabled: value,
                      ),
              ),
              AppTile.toggle(
                icon: LucideIcons.asterisk,
                title: l10n.hideCodes,
                subtitle: l10n.hideCodesSubtitle,
                value: state.hideCodes,
                onChanged: (value) => changeSecurityProtection(
                  context,
                  protection: SecurityProtection.hiddenCodes,
                  enabled: value,
                ),
              ),
              OnlineIconsToggle(
                title: l10n.onlineServiceIcons,
                description: l10n.onlineServiceIconsDescription,
                enabled: state.onlineIconsEnabled,
                onChanged: (value) => context.read<SecurityMutationBloc>().add(
                  SecurityMutationEvent.setOnlineIcons(value),
                ),
              ),
            ],
          ),
          DeviceLockNotice(show: !state.biometricUnlockEnabled),
        ],
      ),
    );
  }
}

/// How the code list behaves day to day.
class _CodesSection extends StatelessWidget {
  const _CodesSection({required this.state});

  final SecurityQueryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final mutation = context.read<SecurityMutationBloc>();
    return AppSection(
      title: l10n.navCodes,
      children: [
        AppTile.toggle(
          icon: LucideIcons.copy,
          title: l10n.tapToCopySetting,
          subtitle: l10n.tapToCopySubtitle,
          value: state.tapToCopyEnabled,
          onChanged: (value) =>
              mutation.add(SecurityMutationEvent.setTapToCopy(value)),
        ),
        AppTile.toggle(
          icon: LucideIcons.skipForward,
          title: l10n.showNextCode,
          subtitle: l10n.showNextCodeSubtitle,
          value: state.showNextCode,
          onChanged: (value) => changeSecurityProtection(
            context,
            protection: SecurityProtection.nextCode,
            enabled: value,
          ),
        ),
        AppTile.toggle(
          icon: LucideIcons.user,
          title: l10n.showAccountName,
          subtitle: l10n.showAccountNameSubtitle,
          value: state.showAccountName,
          onChanged: (value) =>
              mutation.add(SecurityMutationEvent.setAccountNameShown(value)),
        ),
      ],
    );
  }
}

class _AccountsSection extends StatelessWidget {
  const _AccountsSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSection(
      title: l10n.settingsGroupAccounts,
      children: [
        AppTile.navigation(
          icon: LucideIcons.tag,
          title: l10n.manageTags,
          subtitle: l10n.manageTagsSubtitle,
          onTap: () => context.pushNamed(RouteNames.tags),
        ),
        AppTile.navigation(
          icon: LucideIcons.trash2,
          title: l10n.trashTitle,
          subtitle: l10n.trashSubtitle,
          onTap: () => context.pushNamed(RouteNames.trash),
        ),
      ],
    );
  }
}

/// Set once and forgotten, so the row only shows the value and the options
/// open on demand.
class _GeneralSection extends StatelessWidget {
  const _GeneralSection({required this.state});

  final SecurityQueryState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final themes = <AppChoice<String>>[
      (value: 'system', label: l10n.themeSystem),
      (value: 'light', label: l10n.themeLight),
      (value: 'dark', label: l10n.themeDark),
    ];
    final languages = <AppChoice<String>>[
      (value: 'system', label: l10n.languageSystem),
      (value: 'en', label: l10n.languageEnglish),
      (value: 'ne', label: l10n.languageNepali),
    ];
    return AppSection(
      title: l10n.settingsGroupGeneral,
      children: [
        _choiceTile(
          context,
          key: const ValueKey('theme-setting'),
          icon: LucideIcons.sunMoon,
          title: l10n.appTheme,
          choices: themes,
          selected: state.themeMode,
          event: SecurityMutationEvent.setThemeMode,
        ),
        _choiceTile(
          context,
          key: const ValueKey('language-setting'),
          icon: LucideIcons.languages,
          title: l10n.appLanguage,
          choices: languages,
          selected: state.localeCode,
          event: SecurityMutationEvent.setLocaleCode,
        ),
      ],
    );
  }

  Widget _choiceTile(
    BuildContext context, {
    required Key key,
    required IconData icon,
    required String title,
    required List<AppChoice<String>> choices,
    required String selected,
    required SecurityMutationEvent Function(String) event,
  }) => AppTile.navigation(
    key: key,
    icon: icon,
    title: title,
    trailingValue: choices
        .firstWhere(
          (choice) => choice.value == selected,
          orElse: () => choices.first,
        )
        .label,
    onTap: () async {
      final mutation = context.read<SecurityMutationBloc>();
      final value = await showAppChoiceSheet(
        context: context,
        title: title,
        selected: selected,
        choices: choices,
      );
      if (value == null || value == selected || mutation.isClosed) return;
      mutation.add(event(value));
    },
  );
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppSection(
      title: l10n.aboutSection,
      children: [
        AppTile.info(
          icon: LucideIcons.lockKeyhole,
          title: l10n.localEncryptedStorage,
          subtitle: l10n.localEncryptedStorageSubtitle,
        ),
        AppTile.info(
          icon: LucideIcons.image,
          title: l10n.brandIconsCredit,
          subtitle: 'The SVG · https://thesvg.org/',
        ),
        FutureBuilder<String>(
          future: appVersion,
          builder: (context, snapshot) {
            final version = snapshot.data ?? '';
            return AppTile.info(
              icon: LucideIcons.info,
              title: l10n.appTitle,
              subtitle: l10n.versionNumber(version.isEmpty ? '…' : version),
            );
          },
        ),
      ],
    );
  }
}
