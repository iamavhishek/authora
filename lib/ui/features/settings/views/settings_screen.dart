import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/core/branding/launcher_icon_palette.dart';
import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/core/tokn_logo.dart';
import 'package:auth_app/ui/features/security/views/security_protection_confirmation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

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
        final isMacOS = Theme.of(context).platform == TargetPlatform.macOS;
        return Scaffold(
          appBar: AppBar(title: Text(l10n.settingsTitle)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
            children: [
              _SectionLabel(l10n.appearanceSection),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _SettingIcon(
                            icon: Icons.palette_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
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
                              icon: const Icon(Icons.brightness_auto_rounded),
                              label: Text(l10n.themeSystem),
                            ),
                            ButtonSegment(
                              value: 'light',
                              icon: const Icon(Icons.light_mode_outlined),
                              label: Text(l10n.themeLight),
                            ),
                            ButtonSegment(
                              value: 'dark',
                              icon: const Icon(Icons.dark_mode_outlined),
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
                              style: Theme.of(context).textTheme.labelLarge,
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
                            : AppTheme.accentColors.keys.toList().indexOf(
                                    state.accentColor,
                                  ) +
                                  1,
                        choices: _accentChoices(context, state),
                      ),
                      if (SecurityService.supportsLauncherIconSync) ...[
                        const SizedBox(height: 16),
                        BlocBuilder<
                          SecurityMutationBloc,
                          SecurityMutationState
                        >(
                          builder: (context, mutation) => SwitchListTile.adaptive(
                            key: const ValueKey('launcher-icon-sync'),
                            contentPadding: EdgeInsets.zero,
                            secondary: Container(
                              width: 56,
                              height: 56,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F8F6),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outlineVariant,
                                ),
                              ),
                              child: ToknLogo(
                                color:
                                    state.launcherIconSyncEnabled &&
                                        isMacOS &&
                                        state.accentColor == 'system' &&
                                        state.deviceAccent != null
                                    ? Color(state.deviceAccent!)
                                    : AppTheme.accent(
                                        state.launcherIconSyncEnabled
                                            ? LauncherIconPalette.resolve(
                                                state.accentColor,
                                                state.deviceAccent,
                                              )
                                            : 'emerald',
                                      ),
                              ),
                            ),
                            title: Text(
                              isMacOS
                                  ? l10n.dockIconSync
                                  : l10n.launcherIconSync,
                            ),
                            subtitle: Text(
                              isMacOS
                                  ? l10n.dockIconSyncSubtitle
                                  : l10n.launcherIconSyncSubtitle,
                            ),
                            value: state.launcherIconSyncEnabled,
                            onChanged:
                                mutation.status ==
                                    SecurityMutationStatus.inProgress
                                ? null
                                : (
                                    enabled,
                                  ) => context.read<SecurityMutationBloc>().add(
                                    SecurityMutationEvent.setLauncherIconSync(
                                      enabled,
                                    ),
                                  ),
                          ),
                        ),
                      ],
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
                            key: const ValueKey('account-layout-setting'),
                            segments: [
                              ButtonSegment(
                                value: false,
                                icon: const Icon(Icons.view_list_outlined),
                                label: Text(l10n.showListView),
                              ),
                              ButtonSegment(
                                value: true,
                                icon: const Icon(Icons.grid_view_rounded),
                                label: Text(l10n.showGridView),
                              ),
                            ],
                            selected: {state.gridViewEnabled},
                            showSelectedIcon: false,
                            onSelectionChanged: (selection) =>
                                context.read<SecurityMutationBloc>().add(
                                  SecurityMutationEvent.setGridView(
                                    selection.first,
                                  ),
                                ),
                          ),
                        ),
                      ],
                    ],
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
                          _SettingIcon(
                            icon: Icons.language_rounded,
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
                                Text(l10n.appLanguageSubtitle),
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
                              icon: const Icon(Icons.smartphone_rounded),
                              label: Text(l10n.languageSystem),
                            ),
                            ButtonSegment(
                              value: 'en',
                              icon: const Icon(Icons.translate_rounded),
                              label: Text(l10n.languageEnglish),
                            ),
                            ButtonSegment(
                              value: 'ne',
                              icon: const Icon(Icons.translate_rounded),
                              label: Text(l10n.languageNepali),
                            ),
                          ],
                          selected: {state.localeCode},
                          showSelectedIcon: false,
                          onSelectionChanged: (selection) =>
                              context.read<SecurityMutationBloc>().add(
                                SecurityMutationEvent.setLocaleCode(
                                  selection.first,
                                ),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              _SectionLabel(l10n.securityPrivacySection),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _SettingToggle(
                      icon: Icons.fingerprint_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      title: l10n.requireDeviceAuth,
                      subtitle: l10n.requireDeviceAuthSubtitle,
                      value: state.appLockEnabled,
                      onChanged: (value) => changeSecurityProtection(
                        context,
                        protection: SecurityProtection.deviceAuthentication,
                        enabled: value,
                      ),
                    ),
                    const Divider(height: 1, indent: 72),
                    _SettingToggle(
                      icon: Icons.visibility_off_rounded,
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
                    const Divider(height: 1, indent: 72),
                    _SettingToggle(
                      icon: Icons.password_rounded,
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
                    _SettingToggle(
                      icon: Icons.rotate_90_degrees_cw_rounded,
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
                    _SettingToggle(
                      icon: Icons.copy_rounded,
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
                    _SettingToggle(
                      icon: Icons.person_outline_rounded,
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
              ),
              const SizedBox(height: 24),
              _SectionLabel(l10n.dataSection),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: _SettingIcon(
                    icon: Icons.sell_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(l10n.manageTags),
                  subtitle: Text(l10n.manageTagsSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.pushNamed(RouteNames.tags),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: _SettingIcon(
                    icon: Icons.import_export_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(
                    l10n.transferTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(l10n.transferSubtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.pushNamed(RouteNames.transfer),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: const _SettingIcon(
                    icon: Icons.delete_outline_rounded,
                    color: Color(0xFFDC3F4D),
                  ),
                  title: Text(
                    l10n.trashTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    l10n.trashSubtitle,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.pushNamed(RouteNames.trash),
                ),
              ),
              const SizedBox(height: 24),
              _SectionLabel(l10n.aboutSection),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    _InfoTile(
                      icon: Icons.lock_outline_rounded,
                      title: l10n.localEncryptedStorage,
                      subtitle: l10n.localEncryptedStorageSubtitle,
                    ),
                    const Divider(height: 1, indent: 72),
                    _InfoTile(
                      icon: Icons.info_outline_rounded,
                      title: l10n.appTitle,
                      subtitle: l10n.versionNumber,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  Future<void> _setAccent(BuildContext context, String color) async {
    final state = context.read<SecurityQueryBloc>().state;
    if (state.accentColor == color) return;
    if (defaultTargetPlatform == TargetPlatform.android &&
        state.launcherIconSyncEnabled) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(Icons.restart_alt_rounded),
          title: Text(dialogContext.l10n.accentRestartTitle),
          content: Text(dialogContext.l10n.accentRestartBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogContext.l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogContext.l10n.changeAccentColor),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
    }
    if (!context.mounted) return;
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
    Widget palette(BuildContext overlayContext) =>
        BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
          bloc: context.read<SecurityQueryBloc>(),
          builder: (_, state) => ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 560,
              maxHeight: MediaQuery.sizeOf(overlayContext).height * .75,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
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
                        onPressed: () => overlayContext.pop(),
                        icon: const Icon(Icons.close_rounded),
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
                          onSelected: () => overlayContext.pop(),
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
        builder: (sheetContext) =>
            SafeArea(top: false, child: palette(sheetContext)),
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
          (widget.selectedIndex * 84 + 36 - position.viewportDimension / 2)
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
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _controller,
    scrollDirection: Axis.horizontal,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final choice in widget.choices)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: choice,
          ),
      ],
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

class _SettingToggle extends StatelessWidget {
  const _SettingToggle({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
    secondary: _SettingIcon(icon: icon, color: color),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(subtitle),
    ),
    value: value,
    onChanged: onChanged,
  );
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: color.withValues(alpha: .12),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Icon(icon, color: color),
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
                isDevice ? Icons.auto_awesome_rounded : Icons.check_rounded,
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
