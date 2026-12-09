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
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/adaptive_popup.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:authora/ui/core/online_icons_toggle.dart';
import 'package:authora/ui/features/security/views/biometric_setting.dart';
import 'package:authora/ui/features/security/views/device_lock_builder.dart';
import 'package:authora/ui/features/security/views/device_lock_notice.dart';
import 'package:authora/ui/features/security/views/security_protection_confirmation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SecurityMutationBloc, SecurityMutationState>(
    listener: (context, mutation) {
      if (mutation.status == SecurityMutationStatus.success) {
        if (mutation.message case final message?) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(localizeMessage(context.l10n, message))),
          );
        }
      } else if (mutation.status == SecurityMutationStatus.failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizeMessage(
                context.l10n,
                mutation.message ?? 'Could not save settings.',
              ),
            ),
          ),
        );
      }
    },
    child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
      builder: (context, state) {
        final l10n = context.l10n;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settingsTitle)),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                children: [
                  if (state.status == SecurityQueryStatus.error) ...[
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: ListTile(
                        leading: Icon(
                          LucideIcons.triangleAlert,
                          color: Theme.of(context).colorScheme.onErrorContainer,
                        ),
                        title: Text(l10n.couldNotLoadSecurity),
                        trailing: TextButton(
                          onPressed: () =>
                              context.read<SecurityQueryBloc>().add(
                                const SecurityQueryEvent.load(),
                              ),
                          child: Text(l10n.retry),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                  ],
                  AppSectionHeader(l10n.securitySection),
                  DeviceLockBuilder(
                    builder: (context, hasDeviceLock) => AppGroup(
                      footer: l10n.appLockExplanation,
                      footerKey: const ValueKey('app-lock-explanation'),
                      children: [
                        // Without a screen lock there is nothing to unlock
                        // with, so hide the row (unless already on, so it can
                        // still be turned off).
                        if (hasDeviceLock || state.biometricUnlockEnabled)
                          const BiometricSetting(),
                      ],
                    ),
                  ),
                  DeviceLockNotice(show: !state.biometricUnlockEnabled),
                  const SizedBox(height: AppSpace.xl),
                  AppSectionHeader(l10n.privacySection),
                  AppGroup(
                    children: [
                      OnlineIconsToggle(
                        title: l10n.onlineServiceIcons,
                        description: l10n.onlineServiceIconsDescription,
                        enabled: state.onlineIconsEnabled,
                        onChanged: (value) =>
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setOnlineIcons(value),
                            ),
                      ),
                      AppTile.toggle(
                        icon: LucideIcons.eyeOff,
                        color: Theme.of(context).colorScheme.tertiary,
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
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  AppSectionHeader(l10n.codesDisplaySection),
                  AppGroup(
                    children: [
                      AppTile.toggle(
                        icon: LucideIcons.keyRound,
                        color: Theme.of(context).colorScheme.secondary,
                        title: l10n.hideCodes,
                        subtitle: l10n.hideCodesSubtitle,
                        value: state.hideCodes,
                        onChanged: (value) => changeSecurityProtection(
                          context,
                          protection: SecurityProtection.hiddenCodes,
                          enabled: value,
                        ),
                      ),
                      if (state.hideCodes)
                        AppTile.toggle(
                          icon: LucideIcons.copy,
                          color: Theme.of(context).colorScheme.primary,
                          title: l10n.copyWhenHidden,
                          subtitle: l10n.copyWhenHiddenSubtitle,
                          value: state.copyWhenHiddenEnabled,
                          onChanged: (value) =>
                              context.read<SecurityMutationBloc>().add(
                                SecurityMutationEvent.setCopyWhenHidden(value),
                              ),
                        ),
                      AppTile.toggle(
                        icon: LucideIcons.rotateCw,
                        color: Theme.of(context).colorScheme.primary,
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
                        icon: LucideIcons.copy,
                        color: Theme.of(context).colorScheme.primary,
                        title: l10n.tapToCopySetting,
                        subtitle: l10n.tapToCopySubtitle,
                        value: state.tapToCopyEnabled,
                        onChanged: (value) =>
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setTapToCopy(value),
                            ),
                      ),
                      AppTile.toggle(
                        icon: LucideIcons.user,
                        color: Theme.of(context).colorScheme.primary,
                        title: l10n.showAccountName,
                        subtitle: l10n.showAccountNameSubtitle,
                        value: state.showAccountName,
                        onChanged: (value) =>
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setAccountNameShown(value),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  AppSectionHeader(l10n.appearanceSection),
                  AppGroup(
                    dividerIndent: AppSpace.lg,
                    children: [
                      _ThemeSetting(
                        themeMode: state.themeMode,
                        onChanged: (mode) =>
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setThemeMode(mode),
                            ),
                      ),
                      _AccentSetting(
                        accentLabel: l10n.accentColor,
                        showAllLabel: l10n.showAllColors,
                        onShowAll: () => _showAllAccents(context),
                        selectedIndex: state.accentColor == 'system'
                            ? 0
                            : AppTheme.accentColors.keys.toList().indexOf(
                                    state.accentColor,
                                  ) +
                                  1,
                        choices: _accentChoices(context, state),
                      ),
                      if (MediaQuery.sizeOf(context).width >= 600)
                        _AccountLayoutSetting(
                          gridViewEnabled: state.gridViewEnabled,
                          onChanged: (value) =>
                              context.read<SecurityMutationBloc>().add(
                                SecurityMutationEvent.setGridView(value),
                              ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  AppSectionHeader(l10n.languageSection),
                  AppGroup(
                    children: [
                      _LanguageSetting(
                        localeCode: state.localeCode,
                        onSelected: (code) =>
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setLocaleCode(code),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  AppSectionHeader(l10n.dataSection),
                  AppGroup(
                    children: [
                      AppTile.navigation(
                        icon: LucideIcons.tag,
                        title: l10n.manageTags,
                        subtitle: l10n.manageTagsSubtitle,
                        onTap: () => context.pushNamed(RouteNames.tags),
                      ),
                      AppTile.navigation(
                        icon: LucideIcons.arrowDownUp,
                        title: l10n.transferTitle,
                        subtitle: l10n.transferSubtitle,
                        onTap: () => context.pushNamed(RouteNames.transfer),
                      ),
                      AppTile.navigation(
                        icon: LucideIcons.trash2,
                        title: l10n.trashTitle,
                        subtitle: l10n.trashSubtitle,
                        onTap: () => context.pushNamed(RouteNames.trash),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.xl),
                  AppSectionHeader(l10n.aboutSection),
                  AppGroup(
                    children: [
                      AppTile.info(
                        icon: LucideIcons.lockKeyhole,
                        title: l10n.localEncryptedStorage,
                        subtitle: l10n.localEncryptedStorageSubtitle,
                      ),
                      AppTile.info(
                        icon: LucideIcons.signature,
                        title: l10n.brandIconsCredit,
                        subtitle: 'The SVG · https://thesvg.org/',
                      ),
                      FutureBuilder<String>(
                        future: appVersion,
                        builder: (context, snapshot) {
                          final version = snapshot.data;
                          return AppTile.info(
                            icon: LucideIcons.info,
                            title: l10n.appTitle,
                            subtitle: l10n.versionNumber(
                              version == null || version.isEmpty
                                  ? '…'
                                  : version,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  void _setAccent(BuildContext context, String color) {
    if (context.read<SecurityQueryBloc>().state.accentColor == color) return;
    context.read<SecurityMutationBloc>().add(
      SecurityMutationEvent.setAccentColor(color),
    );
  }

  String _accentLabel(BuildContext context, String value) {
    final l10n = context.l10n;
    return switch (value) {
      'emerald' => l10n.accentEmerald,
      'mint' => l10n.accentMint,
      'cyan' => l10n.accentCyan,
      'ocean' => l10n.accentOcean,
      'indigo' => l10n.accentIndigo,
      'violet' => l10n.accentViolet,
      'purple' => l10n.accentPurple,
      'magenta' => l10n.accentMagenta,
      'sunset' => l10n.accentSunset,
      'amber' => l10n.accentAmber,
      'rose' => l10n.accentRose,
      'crimson' => l10n.accentCrimson,
      'forest' => l10n.accentForest,
      'olive' => l10n.accentOlive,
      'lime' => l10n.accentLime,
      'turquoise' => l10n.accentTurquoise,
      'sky' => l10n.accentSky,
      'navy' => l10n.accentNavy,
      'lavender' => l10n.accentLavender,
      'coral' => l10n.accentCoral,
      'copper' => l10n.accentCopper,
      'slate' => l10n.accentSlate,
      _ => value,
    };
  }

  List<Widget> _accentChoices(
    BuildContext context,
    SecurityQueryState state, {
    VoidCallback? onSelected,
    double cardWidth = 72,
  }) {
    void choose(String value) {
      onSelected?.call();
      _setAccent(context, value);
    }

    return [
      _AccentChoice(
        label: context.l10n.accentDevice,
        color: state.deviceAccent == null
            ? Theme.of(context).colorScheme.primary
            : Color(state.deviceAccent!),
        selected: state.accentColor == 'system',
        isDevice: true,
        width: cardWidth,
        onTap: () => choose('system'),
      ),
      for (final entry in AppTheme.accentColors.entries)
        _AccentChoice(
          label: _accentLabel(context, entry.key),
          color: entry.value,
          selected: state.accentColor == entry.key,
          width: cardWidth,
          onTap: () => choose(entry.key),
        ),
    ];
  }

  void _showAllAccents(BuildContext context) {
    showAdaptivePopup<void>(
      context: context,
      contentPadding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.md,
        AppSpace.xl,
        AppSpace.xl,
      ),
      builder: (overlayContext) =>
          BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
            bloc: context.read<SecurityQueryBloc>(),
            builder: (_, state) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.l10n.accentColor,
                        style: Theme.of(overlayContext).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        overlayContext,
                      ).closeButtonTooltip,
                      onPressed: () => Navigator.of(overlayContext).pop(),
                      icon: const Icon(LucideIcons.x),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                Flexible(
                  child: SingleChildScrollView(
                    child: LayoutBuilder(
                      builder: (_, constraints) {
                        // Four equal columns that fill the card.
                        const columns = 4;
                        final width =
                            (constraints.maxWidth -
                                (columns - 1) * AppSpace.md) /
                            columns;
                        return Wrap(
                          spacing: AppSpace.md,
                          runSpacing: AppSpace.md,
                          children: _accentChoices(
                            context,
                            state,
                            cardWidth: width,
                            onSelected: () =>
                                Navigator.of(overlayContext).pop(),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class _ThemeSetting extends StatelessWidget {
  const _ThemeSetting({required this.themeMode, required this.onChanged});

  final String themeMode;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconBadge(icon: LucideIcons.palette),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appTheme,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.appThemeSubtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'system',
                  icon: const Icon(LucideIcons.sunMoon),
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: 'light',
                  icon: const Icon(LucideIcons.sun),
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: 'dark',
                  icon: const Icon(LucideIcons.moon),
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {themeMode},
              showSelectedIcon: false,
              onSelectionChanged: (selection) => onChanged(selection.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentSetting extends StatelessWidget {
  const _AccentSetting({
    required this.accentLabel,
    required this.showAllLabel,
    required this.onShowAll,
    required this.selectedIndex,
    required this.choices,
  });

  final String accentLabel;
  final String showAllLabel;
  final VoidCallback onShowAll;
  final int selectedIndex;
  final List<Widget> choices;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  accentLabel,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              TextButton(
                onPressed: onShowAll,
                child: Text(showAllLabel),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.md),
        _AccentColorRow(
          key: const ValueKey('accent-color-row'),
          selectedIndex: selectedIndex,
          choices: choices,
        ),
      ],
    ),
  );
}

class _AccountLayoutSetting extends StatelessWidget {
  const _AccountLayoutSetting({
    required this.gridViewEnabled,
    required this.onChanged,
  });

  final bool gridViewEnabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.accountLayout,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpace.md),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              key: const ValueKey('account-layout-setting'),
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(LucideIcons.list),
                  label: Text(l10n.showListView),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(LucideIcons.layoutGrid),
                  label: Text(l10n.showGridView),
                ),
              ],
              selected: {gridViewEnabled},
              showSelectedIcon: false,
              onSelectionChanged: (selection) => onChanged(selection.first),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSetting extends StatelessWidget {
  const _LanguageSetting({required this.localeCode, required this.onSelected});

  final String localeCode;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppIconBadge(icon: LucideIcons.languages),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.appLanguage,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.appLanguageSubtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final option in [
                (
                  code: 'system',
                  label: l10n.languageSystem,
                  icon: LucideIcons.globe,
                ),
                (
                  code: 'en',
                  label: l10n.languageEnglish,
                  icon: LucideIcons.languages,
                ),
                (
                  code: 'ne',
                  label: l10n.languageNepali,
                  icon: LucideIcons.languages,
                ),
              ])
                ChoiceChip(
                  key: ValueKey('language-${option.code}'),
                  label: Text(option.label),
                  avatar: Icon(
                    localeCode == option.code ? LucideIcons.check : option.icon,
                    size: 16,
                    color: localeCode == option.code
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                  ),
                  selected: localeCode == option.code,
                  showCheckmark: false,
                  selectedColor: scheme.primary.withValues(alpha: .12),
                  backgroundColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  elevation: 0,
                  pressElevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                  labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: localeCode == option.code
                        ? scheme.primary
                        : scheme.onSurface,
                    fontWeight: localeCode == option.code
                        ? FontWeight.w600
                        : FontWeight.w500,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.control),
                  ),
                  side: BorderSide(
                    color: localeCode == option.code
                        ? scheme.primary
                        : scheme.outlineVariant,
                  ),
                  onSelected: (_) => onSelected(option.code),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AccentColorRow extends StatefulWidget {
  const _AccentColorRow({
    super.key,
    required this.selectedIndex,
    required this.choices,
  });

  final int selectedIndex;
  final List<Widget> choices;

  @override
  State<_AccentColorRow> createState() => _AccentColorRowState();
}

class _AccentColorRowState extends State<_AccentColorRow> {
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollToSelection(animate: false);
  }

  @override
  void didUpdateWidget(covariant _AccentColorRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _scrollToSelection(animate: true);
    }
  }

  void _scrollToSelection({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final position = _controller.position;
      final offset =
          (16 + widget.selectedIndex * 88 + 36 - position.viewportDimension / 2)
              .clamp(position.minScrollExtent, position.maxScrollExtent)
              .toDouble();
      if (animate) {
        _controller.animateTo(
          offset,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _controller.jumpTo(offset);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  // The row is exactly as tall as its tallest card: no fixed height, so cards
  // are not stretched past their content, yet long (wrapping) labels still fit.
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _controller,
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
    child: IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < widget.choices.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpace.lg),
            widget.choices[i],
          ],
        ],
      ),
    ),
  );
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.isDevice = false,
    this.width = 72,
  });
  final double width;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  final bool isDevice;

  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label accent color',
    selected: selected,
    button: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .12) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.control),
          border: Border.all(
            color: selected
                ? color
                : Theme.of(context).colorScheme.outlineVariant,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDevice ? LucideIcons.sparkles : LucideIcons.check,
                size: 16,
                color: selected || isDevice ? Colors.white : Colors.transparent,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    ),
  );
}
