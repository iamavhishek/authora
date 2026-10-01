import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';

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
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(mutation.message ?? 'Settings saved.')),
            );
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
            appBar: AppBar(
              title: const Text(
                'Settings',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              backgroundColor: Colors.transparent,
            ),
            body: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                _SecurityHero(
                  activeCount:
                      (state.appLockEnabled ? 1 : 0) +
                      (state.screenPrivacyEnabled ? 1 : 0),
                ),
                const SizedBox(height: 28),
                const _SectionLabel('SECURITY & PRIVACY'),
                const SizedBox(height: 8),
                Card(
                  child: Column(
                    children: [
                      _SettingToggle(
                        icon: Icons.fingerprint_rounded,
                        color: const Color(0xFF4F46E5),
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
                        color: const Color(0xFF0891B2),
                        title: 'Screen privacy',
                        subtitle:
                            'Hide previews and block captures where supported',
                        value: state.screenPrivacyEnabled,
                        onChanged: (value) => context
                            .read<SecurityMutationBloc>()
                            .add(SecurityMutationEvent.setScreenPrivacy(value)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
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
}

class _SecurityHero extends StatelessWidget {
  const _SecurityHero({required this.activeCount});
  final int activeCount;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(
            Icons.shield_rounded,
            color: Theme.of(context).colorScheme.onPrimary,
            size: 30,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Protection at a glance',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text('$activeCount of 2 protections active'),
            ],
          ),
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
    padding: const EdgeInsets.only(left: 8),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
        color: Theme.of(context).colorScheme.primary,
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
    contentPadding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
    secondary: Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: color),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
    subtitle: Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(subtitle),
    ),
    value: value,
    onChanged: onChanged,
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
