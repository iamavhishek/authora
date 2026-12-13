import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_segmented.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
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
  /// Device plus eleven accents fill two rows of six.
  static const _collapsedAccentCount = 11;
  bool _showAllAccents = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SettingsPageShell(
      title: l10n.appearanceSection,
      content: (context, state) => [
        AppSectionHeader(l10n.appTheme),
        AppSegmented<String>(
          key: const ValueKey('theme-setting'),
          segments: [
            AppSegment(
              value: 'system',
              icon: LucideIcons.smartphone,
              label: l10n.themeSystem,
            ),
            AppSegment(
              value: 'light',
              icon: LucideIcons.sun,
              label: l10n.themeLight,
            ),
            AppSegment(
              value: 'dark',
              icon: LucideIcons.moon,
              label: l10n.themeDark,
            ),
          ],
          selected: state.themeMode,
          onChanged: (value) => context.read<SecurityMutationBloc>().add(
            SecurityMutationEvent.setThemeMode(value),
          ),
        ),
        const SizedBox(height: Space.s1),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.s1),
          child: Text(
            l10n.appThemeSubtitle,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: Space.s3),
        AppSectionHeader(l10n.accentColor),
        _accentGrid(context, state),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const ValueKey('accent-show-more'),
            onPressed: () => setState(() => _showAllAccents = !_showAllAccents),
            child: Text(
              _showAllAccents ? l10n.showLessColors : l10n.showMoreColors,
            ),
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= 600) ...[
          const SizedBox(height: Space.s3),
          AppSectionHeader(l10n.accountLayout),
          _AccountLayoutSetting(
            gridViewEnabled: state.gridViewEnabled,
            onChanged: (value) => context.read<SecurityMutationBloc>().add(
              SecurityMutationEvent.setGridView(value),
            ),
          ),
        ],
      ],
    );
  }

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
    final scheme = Theme.of(context).colorScheme;
    final deviceColor = state.deviceAccent == null
        ? scheme.primary
        : Color(state.deviceAccent!);
    return GridView.count(
      crossAxisCount: 6,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: Space.s1,
      crossAxisSpacing: Space.s1,
      children: [
        _AccentSwatch(
          key: const ValueKey('accent-system'),
          label: context.l10n.accentDevice,
          color: deviceColor,
          selected: state.accentColor == 'system',
          isDevice: true,
          onTap: () => _setAccent(context, 'system'),
        ),
        for (final entry in accents)
          _AccentSwatch(
            key: ValueKey('accent-${entry.key}'),
            label: _accentLabel(context, entry.key),
            color: entry.value,
            selected: state.accentColor == entry.key,
            onTap: () => _setAccent(context, entry.key),
          ),
      ],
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
    return AppSegmented<bool>(
      key: const ValueKey('account-layout-setting'),
      segments: [
        AppSegment(
          value: false,
          icon: LucideIcons.list,
          label: l10n.showListView,
        ),
        AppSegment(
          value: true,
          icon: LucideIcons.layoutGrid,
          label: l10n.showGridView,
        ),
      ],
      selected: gridViewEnabled,
      onChanged: onChanged,
    );
  }
}

/// Round accent swatch with a check (or sparkles for the device accent).
class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    super.key,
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
      customBorder: const CircleBorder(),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.onSurface
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Icon(
          isDevice ? LucideIcons.sparkles : LucideIcons.check,
          color: selected || isDevice ? Colors.white : Colors.transparent,
        ),
      ),
    ),
  );
}
