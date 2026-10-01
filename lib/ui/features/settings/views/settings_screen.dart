import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/core/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      BlocListener<SecurityMutationBloc, SecurityMutationState>(
        listener: (context, mutation) {
          if (mutation.status == SecurityMutationStatus.success) {
            context.read<SecurityQueryBloc>().add(
              const SecurityQueryEvent.refresh(),
            );
            if (mutation.message case final message?) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(message)),
              );
            }
          } else if (mutation.status == SecurityMutationStatus.failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(mutation.message ?? 'Could not save settings.'),
              ),
            );
          }
        },
        child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
          builder: (context, state) => Scaffold(
            appBar: AppBar(title: const Text('Settings')),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                const _SectionLabel('APPEARANCE'),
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
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'App theme',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text('Choose how Authly looks'),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            segments: const [
                              ButtonSegment(
                                value: 'system',
                                icon: Icon(Icons.brightness_auto_rounded),
                                label: Text('System'),
                              ),
                              ButtonSegment(
                                value: 'light',
                                icon: Icon(Icons.light_mode_outlined),
                                label: Text('Light'),
                              ),
                              ButtonSegment(
                                value: 'dark',
                                icon: Icon(Icons.dark_mode_outlined),
                                label: Text('Dark'),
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
                        Text(
                          'Accent color',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 76,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: AppTheme.accentColors.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 12),
                            itemBuilder: (context, index) {
                              if (index == 0) {
                                return _AccentChoice(
                                  label: 'Device',
                                  color: state.deviceAccent == null
                                      ? Theme.of(context).colorScheme.primary
                                      : Color(state.deviceAccent!),
                                  selected: state.accentColor == 'system',
                                  isDevice: true,
                                  onTap: () => _setAccent(context, 'system'),
                                );
                              }
                              final entry = AppTheme.accentColors.entries
                                  .elementAt(index - 1);
                              return _AccentChoice(
                                label: _accentLabel(entry.key),
                                color: entry.value,
                                selected: state.accentColor == entry.key,
                                onTap: () => _setAccent(context, entry.key),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionLabel('SECURITY & PRIVACY'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      _SettingToggle(
                        icon: Icons.fingerprint_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        title: 'Require device authentication',
                        subtitle:
                            'Use biometrics or your device PIN to open Authly',
                        value: state.appLockEnabled,
                        onChanged: (value) => context
                            .read<SecurityMutationBloc>()
                            .add(SecurityMutationEvent.setAppLock(value)),
                      ),
                      const Divider(height: 1, indent: 72),
                      _SettingToggle(
                        icon: Icons.visibility_off_rounded,
                        color: Theme.of(context).colorScheme.tertiary,
                        title: 'Screen privacy',
                        subtitle:
                            'Hide previews and block captures where supported',
                        value: state.screenPrivacyEnabled,
                        onChanged: (value) => context
                            .read<SecurityMutationBloc>()
                            .add(SecurityMutationEvent.setScreenPrivacy(value)),
                      ),
                      const Divider(height: 1, indent: 72),
                      _SettingToggle(
                        icon: Icons.password_rounded,
                        color: Theme.of(context).colorScheme.secondary,
                        title: 'Hide verification codes',
                        subtitle: 'Display codes as ### ###',
                        value: state.hideCodes,
                        onChanged: (value) => context
                            .read<SecurityMutationBloc>()
                            .add(SecurityMutationEvent.setCodesHidden(value)),
                      ),
                      const Divider(height: 1, indent: 72),
                      _SettingToggle(
                        icon: Icons.rotate_90_degrees_cw_rounded,
                        color: Theme.of(context).colorScheme.primary,
                        title: 'Show next code',
                        subtitle:
                            'Preview the code coming after the current one',
                        value: state.showNextCode,
                        onChanged: (value) =>
                            context.read<SecurityMutationBloc>().add(
                              SecurityMutationEvent.setNextCodeShown(value),
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionLabel('DATA'),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    leading: const _SettingIcon(
                      icon: Icons.delete_outline_rounded,
                      color: Color(0xFFDC3F4D),
                    ),
                    title: const Text(
                      'Trash',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Restore or permanently delete accounts',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.pushNamed(RouteNames.trash),
                  ),
                ),
                const SizedBox(height: 24),
                const _SectionLabel('ABOUT'),
                const SizedBox(height: 8),
                const Card(
                  child: Column(
                    children: [
                      _InfoTile(
                        icon: Icons.lock_outline_rounded,
                        title: 'Local encrypted storage',
                        subtitle: 'Secrets never leave this device',
                      ),
                      Divider(height: 1, indent: 72),
                      _InfoTile(
                        icon: Icons.info_outline_rounded,
                        title: 'Authly',
                        subtitle: 'Version 1.0.0',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  void _setAccent(BuildContext context, String color) => context
      .read<SecurityMutationBloc>()
      .add(SecurityMutationEvent.setAccentColor(color));

  String _accentLabel(String value) => switch (value) {
    'emerald' => 'Emerald',
    'mint' => 'Mint',
    'cyan' => 'Cyan',
    'ocean' => 'Ocean',
    'indigo' => 'Indigo',
    'violet' => 'Violet',
    'purple' => 'Purple',
    'magenta' => 'Magenta',
    'sunset' => 'Sunset',
    'amber' => 'Amber',
    'rose' => 'Rose',
    'crimson' => 'Crimson',
    _ => value,
  };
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
  final ValueChanged<bool> onChanged;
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
