import 'package:auth_app/ui/core/online_icons_toggle.dart';
import 'package:auth_app/ui/features/settings/views/setting_toggle.dart';
import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/features/security/views/security_protection_confirmation.dart';
import 'package:auth_app/ui/features/security/views/app_pin_setting.dart';
import 'package:flutter/material.dart';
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
        context.read<SecurityQueryBloc>().add(
          const SecurityQueryEvent.refresh(),
        );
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
                  _SectionLabel(l10n.appearanceSection),
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children:
                            [
                              Row(
                                children: [
                                  SettingIcon(
                                    icon: LucideIcons.palette,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.appTheme,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(l10n.appThemeSubtitle),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<String>(
                                  segments: [
                                    ButtonSegment(
                                      value: 'system',
                                      icon: const Icon(
                                        LucideIcons.sunMoon,
                                      ),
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
                                  selected: {state.themeMode},
                                  showSelectedIcon: false,
                                  onSelectionChanged: (selection) =>
                                      context.read<SecurityMutationBloc>().add(
                                        SecurityMutationEvent.setThemeMode(
                                          selection.first,
                                        ),
                                      ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l10n.accentColor,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => _showAllAccents(context),
                                    child: Text(l10n.showAllColors),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _AccentColorRow(
                                key: const ValueKey('accent-color-row'),
                                selectedIndex: state.accentColor == 'system'
                                    ? 0
                                    : AppTheme.accentColors.keys
                                              .toList()
                                              .indexOf(
                                                state.accentColor,
                                              ) +
                                          1,
                                choices: _accentChoices(context, state),
                              ),
                              if (MediaQuery.sizeOf(context).width >= 600) ...[
                                const SizedBox(height: 24),
                                Text(
                                  l10n.accountLayout,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: SegmentedButton<bool>(
                                    key: const ValueKey(
                                      'account-layout-setting',
                                    ),
                                    segments: [
                                      ButtonSegment(
                                        value: false,
                                        icon: const Icon(LucideIcons.list),
                                        label: Text(l10n.showListView),
                                      ),
                                      ButtonSegment(
                                        value: true,
                                        icon: const Icon(
                                          LucideIcons.layoutGrid,
                                        ),
                                        label: Text(l10n.showGridView),
                                      ),
                                    ],
                                    selected: {state.gridViewEnabled},
                                    showSelectedIcon: false,
                                    onSelectionChanged: (selection) => context
                                        .read<SecurityMutationBloc>()
                                        .add(
                                          SecurityMutationEvent.setGridView(
                                            selection.first,
                                          ),
                                        ),
                                  ),
                                ),
                              ],
                            ].map((child) {
                              if (child is _AccentColorRow) return child;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                child: child,
                              );
                            }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(l10n.languageSection),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SettingIcon(
                                icon: LucideIcons.languages,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.appLanguage,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.appLanguageSubtitle,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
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
                                    state.localeCode == option.code
                                        ? LucideIcons.check
                                        : option.icon,
                                    size: 16,
                                    color: state.localeCode == option.code
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                  ),
                                  selected: state.localeCode == option.code,
                                  showCheckmark: false,
                                  selectedColor: Theme.of(context)
                                      .colorScheme
                                      .primary
                                      .withValues(alpha: .12),
                                  backgroundColor: Colors.transparent,
                                  surfaceTintColor: Colors.transparent,
                                  elevation: 0,
                                  pressElevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  labelPadding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  labelStyle: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: state.localeCode == option.code
                                            ? Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                            : Theme.of(context)
                                                  .colorScheme
                                                  .onSurface,
                                        fontWeight:
                                            state.localeCode == option.code
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  side: BorderSide(
                                    color: state.localeCode == option.code
                                        ? Theme.of(context).colorScheme.primary
                                        : Theme.of(context)
                                              .colorScheme
                                              .outlineVariant,
                                  ),
                                  onSelected: (_) =>
                                      context.read<SecurityMutationBloc>().add(
                                        SecurityMutationEvent.setLocaleCode(
                                          option.code,
                                        ),
                                      ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(l10n.securitySection),
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        const BiometricSetting(),
                        const Divider(height: 1, indent: 72),
                        AppPinSetting(
                          enabled: state.appPinEnabled,
                          showBiometrics: false,
                          onOpen: () => context.pushNamed(RouteNames.appPin),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(l10n.privacySection),
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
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
                        const Divider(height: 1, indent: 72),
                        SettingToggle(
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
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(l10n.codesDisplaySection),
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        SettingToggle(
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
                        const Divider(height: 1, indent: 72),
                        if (state.hideCodes) ...[
                          SettingToggle(
                            icon: LucideIcons.copy,
                            color: Theme.of(context).colorScheme.primary,
                            title: l10n.copyWhenHidden,
                            subtitle: l10n.copyWhenHiddenSubtitle,
                            value: state.copyWhenHiddenEnabled,
                            onChanged: (value) =>
                                context.read<SecurityMutationBloc>().add(
                                  SecurityMutationEvent.setCopyWhenHidden(
                                    value,
                                  ),
                                ),
                          ),
                          const Divider(height: 1, indent: 72),
                        ],
                        SettingToggle(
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
                        const Divider(height: 1, indent: 72),
                        SettingToggle(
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
                        const Divider(height: 1, indent: 72),
                        SettingToggle(
                          icon: LucideIcons.user,
                          color: Theme.of(context).colorScheme.primary,
                          title: l10n.showAccountName,
                          subtitle: l10n.showAccountNameSubtitle,
                          value: state.showAccountName,
                          onChanged: (value) =>
                              context.read<SecurityMutationBloc>().add(
                                SecurityMutationEvent.setAccountNameShown(
                                  value,
                                ),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(l10n.dataSection),
                  const SizedBox(height: 8),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        _SettingsLinkTile(
                          icon: LucideIcons.tag,
                          title: l10n.manageTags,
                          subtitle: l10n.manageTagsSubtitle,
                          onTap: () => context.pushNamed(RouteNames.tags),
                        ),
                        const Divider(height: 1, indent: 72),
                        _SettingsLinkTile(
                          icon: LucideIcons.arrowDownUp,
                          title: l10n.transferTitle,
                          subtitle: l10n.transferSubtitle,
                          onTap: () => context.pushNamed(RouteNames.transfer),
                        ),
                        const Divider(height: 1, indent: 72),
                        _SettingsLinkTile(
                          icon: LucideIcons.trash2,
                          title: l10n.trashTitle,
                          subtitle: l10n.trashSubtitle,
                          onTap: () => context.pushNamed(RouteNames.trash),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(l10n.aboutSection),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _InfoTile(
                          icon: LucideIcons.lockKeyhole,
                          title: l10n.localEncryptedStorage,
                          subtitle: l10n.localEncryptedStorageSubtitle,
                        ),
                        const Divider(height: 1, indent: 72),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: SettingIcon(
                            icon: LucideIcons.signature,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(
                            l10n.brandIconsCredit,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: const SelectableText(
                            'The SVG · https://thesvg.org/',
                          ),
                        ),
                        const Divider(height: 1, indent: 72),
                        _InfoTile(
                          icon: LucideIcons.info,
                          title: l10n.appTitle,
                          subtitle: l10n.versionNumber,
                        ),
                      ],
                    ),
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
        onTap: () => choose('system'),
      ),
      for (final entry in AppTheme.accentColors.entries)
        _AccentChoice(
          label: _accentLabel(context, entry.key),
          color: entry.value,
          selected: state.accentColor == entry.key,
          onTap: () => choose(entry.key),
        ),
    ];
  }

  void _showAllAccents(BuildContext context) {
    Widget palette(BuildContext overlayContext, {bool bottomSheet = false}) =>
        BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
          bloc: context.read<SecurityQueryBloc>(),
          builder: (_, state) => ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.sizeOf(overlayContext).height * .75,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, bottomSheet ? 0 : 24, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                        tooltip: MaterialLocalizations.of(overlayContext)
                            .closeButtonTooltip,
                        onPressed: () => Navigator.of(overlayContext).pop(),
                        icon: const Icon(LucideIcons.x),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: _accentChoices(
                          context,
                          state,
                          onSelected: () => Navigator.of(overlayContext).pop(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    final desktop = switch (Theme.of(context).platform) {
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux => true,
      _ => false,
    };
    if (desktop || MediaQuery.sizeOf(context).width >= 600) {
      showDialog<void>(
        useRootNavigator: false,
        context: context,
        builder: (dialogContext) => Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: palette(dialogContext),
        ),
      );
    } else {
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          top: false,
          child: palette(sheetContext, bottomSheet: true),
        ),
      );
    }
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
  Widget build(BuildContext context) => SizedBox(
    height: 64 + MediaQuery.textScalerOf(context).scale(11) * 4.2,
    child: ListView.separated(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: widget.choices.length,
      separatorBuilder: (_, _) => const SizedBox(width: 16),
      itemBuilder: (_, index) => widget.choices[index],
    ),
  );
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: .8,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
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
  });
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
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 72,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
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

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title, subtitle;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    leading: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Text(subtitle),
  );
}

class _SettingsLinkTile extends StatelessWidget {
  const _SettingsLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
    leading: SettingIcon(
      icon: icon,
      color: Theme.of(context).colorScheme.primary,
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        subtitle,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          height: 1.4,
        ),
      ),
    ),
    trailing: const Icon(LucideIcons.chevronRight),
    onTap: onTap,
  );
}
