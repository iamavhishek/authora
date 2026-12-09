import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/features/settings/views/settings_page_shell.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class AppearanceSettingsPage extends StatefulWidget {
  const AppearanceSettingsPage({super.key});

  @override
  State<AppearanceSettingsPage> createState() => _AppearanceSettingsPageState();
}

class _AppearanceSettingsPageState extends State<AppearanceSettingsPage> {
  /// Device plus seven accents fill two rows of four.
  static const _collapsedAccentCount = 7;
  bool _showAllAccents = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsPageShell(
      title: l10n.appearanceSection,
      content: (context, state) => [
        AppSectionHeader(l10n.appTheme),
        AppGroup(
          dividerIndent: Space.s2,
          footer: l10n.appThemeSubtitle,
          children: [
            for (final option in [
              (mode: 'system', label: l10n.themeSystem),
              (mode: 'light', label: l10n.themeLight),
              (mode: 'dark', label: l10n.themeDark),
            ])
              AppTile.action(
                key: ValueKey('theme-${option.mode}'),
                title: option.label,
                selected: state.themeMode == option.mode,
                trailingOverride: _selectedCheck(
                  context,
                  state.themeMode == option.mode,
                ),
                onTap: () => context.read<SecurityMutationBloc>().add(
                  SecurityMutationEvent.setThemeMode(option.mode),
                ),
              ),
          ],
        ),
        const SizedBox(height: Space.s3),
        AppSectionHeader(l10n.accentColor),
        AppGroup(
          dividerIndent: Space.s2,
          children: [
            Padding(
              padding: const EdgeInsets.all(Space.s2),
              child: _accentGrid(context, state),
            ),
            TextButton(
              key: const ValueKey('accent-show-more'),
              onPressed: () =>
                  setState(() => _showAllAccents = !_showAllAccents),
              child: Text(
                _showAllAccents ? l10n.showLessColors : l10n.showMoreColors,
              ),
            ),
          ],
        ),
        if (MediaQuery.sizeOf(context).width >= 600) ...[
          const SizedBox(height: Space.s3),
          AppSectionHeader(l10n.accountLayout),
          AppGroup(
            children: [
              _AccountLayoutSetting(
                gridViewEnabled: state.gridViewEnabled,
                onChanged: (value) => context.read<SecurityMutationBloc>().add(
                  SecurityMutationEvent.setGridView(value),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget? _selectedCheck(BuildContext context, bool selected) => selected
      ? Icon(
          LucideIcons.check,
          color: Theme.of(context).colorScheme.primary,
        )
      : null;

  Widget _accentGrid(BuildContext context, SecurityQueryState state) {
    final all = AppTheme.accentColors.entries.toList();
    final visible = all.take(_collapsedAccentCount).toList();
    // Keep the chosen accent visible while the grid is collapsed.
    final selected = all
        .where((entry) => entry.key == state.accentColor)
        .toList();
    if (!_showAllAccents &&
        selected.isNotEmpty &&
        !visible.any((entry) => entry.key == state.accentColor)) {
      visible[visible.length - 1] = selected.first;
    }
    final accents = _showAllAccents ? all : visible;

    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 4;
        final width =
            (constraints.maxWidth - (columns - 1) * Space.s1) / columns;
        return Wrap(
          spacing: Space.s1,
          runSpacing: Space.s1,
          children: [
            _AccentChoice(
              key: const ValueKey('accent-system'),
              label: context.l10n.accentDevice,
              color: state.deviceAccent == null
                  ? Theme.of(context).colorScheme.primary
                  : Color(state.deviceAccent!),
              selected: state.accentColor == 'system',
              isDevice: true,
              width: width,
              onTap: () => _setAccent(context, 'system'),
            ),
            for (final entry in accents)
              _AccentChoice(
                key: ValueKey('accent-${entry.key}'),
                label: _accentLabel(context, entry.key),
                color: entry.value,
                selected: state.accentColor == entry.key,
                width: width,
                onTap: () => _setAccent(context, entry.key),
              ),
          ],
        );
      },
    );
  }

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
      padding: const EdgeInsets.all(Space.s2),
      child: SizedBox(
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
    );
  }
}

class _AccentChoice extends StatelessWidget {
  const _AccentChoice({
    super.key,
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
      borderRadius: BorderRadius.circular(Radii.sm),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: width,
        padding: const EdgeInsets.symmetric(vertical: Space.s1),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: .12) : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.sm),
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
            const SizedBox(height: Space.s1),
            Text(
              label,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.text.labelMedium,
            ),
          ],
        ),
      ),
    ),
  );
}
