import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:auth_app/ui/features/security/views/security_protection_confirmation.dart';
import 'package:auth_app/data/services/security_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  static const _pageCount = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pageCount - 1) {
      context.read<SecurityMutationBloc>().add(
        const SecurityMutationEvent.completeOnboarding(),
      );
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocListener<SecurityMutationBloc, SecurityMutationState>(
    listener: (context, mutation) {
      if (mutation.status == SecurityMutationStatus.success) {
        context.read<SecurityQueryBloc>().add(
          const SecurityQueryEvent.refresh(),
        );
      } else if (mutation.status == SecurityMutationStatus.failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mutation.message ?? 'Could not save setup.')),
        );
      }
    },
    child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  _BrandMark(color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  const Text(
                    'Tokn',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                  ),
                  const Spacer(),
                  Text(
                    '${_page + 1} of $_pageCount',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (value) => setState(() => _page = value),
                children: const [
                  _WelcomeStep(),
                  _PrivacyStep(),
                  _AppearanceStep(),
                  _SecurityStep(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pageCount,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: index == _page ? 24 : 7,
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          color: index == _page
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      if (_page > 0)
                        TextButton(
                          onPressed: () => _controller.previousPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOut,
                          ),
                          child: const Text('Back'),
                        ),
                      if (_page > 0) const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: _next,
                          child: Text(
                            _page == _pageCount - 1
                                ? 'Finish setup'
                                : 'Continue',
                          ),
                        ),
                      ),
                    ],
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

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep();
  @override
  Widget build(BuildContext context) => const _StepShell(
    icon: Icons.password_rounded,
    title: 'Your codes, without the clutter',
    description: 'Tokn creates secure verification codes for the accounts you already use.',
    child: Column(
      children: [
        _FeatureTile(
          icon: Icons.qr_code_scanner_rounded,
          title: 'Add in seconds',
          subtitle: 'Scan a QR code, choose an image, or enter a key.',
        ),
        SizedBox(height: 10),
        _FeatureTile(
          icon: Icons.timer_outlined,
          title: 'Always ready',
          subtitle: 'Fresh verification codes, even when you are offline.',
        ),
      ],
    ),
  );
}

class _PrivacyStep extends StatelessWidget {
  const _PrivacyStep();
  @override
  Widget build(BuildContext context) => const _StepShell(
    icon: Icons.shield_outlined,
    title: 'Private by design',
    description: 'Your account secrets stay encrypted on this device. Tokn does not need an account or cloud connection.',
    child: Column(
      children: [
        _FeatureTile(
          icon: Icons.cloud_off_outlined,
          title: 'Works offline',
          subtitle: 'Code generation never depends on a server.',
        ),
        SizedBox(height: 10),
        _FeatureTile(
          icon: Icons.phonelink_lock_outlined,
          title: 'Device protected',
          subtitle: 'Use screen privacy and device authentication.',
        ),
      ],
    ),
  );
}

class _AppearanceStep extends StatelessWidget {
  const _AppearanceStep();
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
    builder: (context, state) => _StepShell(
      icon: Icons.palette_outlined,
      title: 'Make it yours',
      description: 'Choose a display mode and accent. You can change these later in Settings.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'system', label: Text('System')),
                ButtonSegment(value: 'light', label: Text('Light')),
                ButtonSegment(value: 'dark', label: Text('Dark')),
              ],
              selected: {state.themeMode},
              showSelectedIcon: false,
              onSelectionChanged: (value) => context
                  .read<SecurityMutationBloc>()
                  .add(SecurityMutationEvent.setThemeMode(value.first)),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Accent color',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: AppTheme.accentColors.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final entry = AppTheme.accentColors.entries.elementAt(index);
                final selected = state.accentColor == entry.key;
                return InkWell(
                  onTap: () => context.read<SecurityMutationBloc>().add(
                    SecurityMutationEvent.setAccentColor(entry.key),
                  ),
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    width: 48,
                    decoration: BoxDecoration(
                      color: entry.value,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class _SecurityStep extends StatelessWidget {
  const _SecurityStep();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
        builder: (context, state) => _StepShell(
          icon: Icons.security_rounded,
          title: 'Set your protection',
          description: 'Choose how Tokn protects codes on this phone.',
          child: Card(
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  title: const Text('Require device authentication'),
                  subtitle: const Text(
                    'Use biometrics, PIN, or device password',
                  ),
                  value: state.appLockEnabled,
                  onChanged: (value) => changeSecurityProtection(
                    context,
                    protection: SecurityProtection.deviceAuthentication,
                    enabled: value,
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile.adaptive(
                  title: const Text('Screen privacy'),
                  subtitle: Text(SecurityService.screenPrivacyDescription),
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
        ),
      );
}

class _StepShell extends StatelessWidget {
  const _StepShell({
    required this.icon,
    required this.title,
    required this.description,
    required this.child,
  });
  final IconData icon;
  final String title;
  final String description;
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Icon(
            icon,
            size: 36,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            fontSize: 30,
            height: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          description,
          style: TextStyle(
            fontSize: 16,
            height: 1.45,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        child,
      ],
    ),
  );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Icon(
      Icons.shield_rounded,
      size: 20,
      color: Theme.of(context).colorScheme.onPrimary,
    ),
  );
}
