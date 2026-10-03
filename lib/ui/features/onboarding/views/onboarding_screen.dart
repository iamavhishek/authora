import 'package:auth_app/core/l10n/l10n_helpers.dart';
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
import 'package:auth_app/ui/core/tag_pill.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_token_card.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  bool _moving = false;
  String? _error;
  static const _pageCount = 4;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_moving) return;
    if (_page == _pageCount - 1) {
      context.read<SecurityMutationBloc>().add(
        const SecurityMutationEvent.completeOnboarding(),
      );
      return;
    }
    setState(() => _moving = true);
    await _controller.nextPage(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    if (mounted) setState(() => _moving = false);
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final busy = context.select(
      (SecurityMutationBloc bloc) =>
          bloc.state.status == SecurityMutationStatus.inProgress,
    );
    return BlocListener<SecurityMutationBloc, SecurityMutationState>(
      listener: (context, mutation) {
        if (mutation.status == SecurityMutationStatus.success) {
          setState(() => _error = null);
          context.read<SecurityQueryBloc>().add(
            const SecurityQueryEvent.refresh(),
          );
        } else if (mutation.status == SecurityMutationStatus.failure) {
          setState(
            () => _error = mutation.message == null
                ? context.l10n.onboardingSaveFailed
                : localizeMessage(context.l10n, mutation.message),
          );
        } else if (mutation.status == SecurityMutationStatus.inProgress) {
          setState(() => _error = null);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
                    child: Row(
                      children: [
                        _BrandMark(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            context.l10n.appTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          constraints: const BoxConstraints(maxWidth: 140),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Text(
                            context.l10n.pageOf(_page + 1, _pageCount),
                            style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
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
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                    child: Column(
                      children: [
                        if (_error != null) ...[
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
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
                                    : Theme.of(context)
                                          .colorScheme
                                          .outlineVariant,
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
                                onPressed: busy || _moving
                                    ? null
                                    : () => _controller.previousPage(
                                        duration:
                                            MediaQuery.disableAnimationsOf(
                                              context,
                                            )
                                            ? Duration.zero
                                            : const Duration(milliseconds: 280),
                                        curve: Curves.easeOut,
                                      ),
                                child: Text(context.l10n.back),
                              ),
                            if (_page > 0) const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton(
                                onPressed: busy || _moving ? null : _next,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _page == _pageCount - 1
                                            ? context.l10n.finishSetup
                                            : context.l10n.continueAction,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    if (busy)
                                      SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                      )
                                    else
                                      Icon(
                                        _page == _pageCount - 1
                                            ? Icons.check_rounded
                                            : Icons.arrow_forward_rounded,
                                        size: 20,
                                      ),
                                  ],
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
        ),
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep();
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StepShell(
      icon: Icons.password_rounded,
      title: l10n.welcomeTitle,
      description: l10n.welcomeDesc,
      visual: OnboardingTokenCard(
        title: l10n.onboardingSampleAccount,
        caption: l10n.onboardingSampleCode,
      ),
      child: Column(
        children: [
          _FeatureTile(
            icon: Icons.qr_code_scanner_rounded,
            title: l10n.addInSeconds,
            subtitle: l10n.addInSecondsSubtitle,
          ),
          const SizedBox(height: 10),
          _FeatureTile(
            icon: Icons.timer_outlined,
            title: l10n.alwaysReady,
            subtitle: l10n.alwaysReadySubtitle,
          ),
        ],
      ),
    );
  }
}

class _PrivacyStep extends StatelessWidget {
  const _PrivacyStep();
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StepShell(
      icon: Icons.shield_outlined,
      title: l10n.privateByDesign,
      description: l10n.privateByDesignDesc,
      child: Column(
        children: [
          _FeatureTile(
            icon: Icons.cloud_off_outlined,
            title: l10n.worksOffline,
            subtitle: l10n.worksOfflineSubtitle,
          ),
          const SizedBox(height: 10),
          _FeatureTile(
            icon: Icons.phonelink_lock_outlined,
            title: l10n.deviceProtected,
            subtitle: l10n.deviceProtectedSubtitle,
          ),
        ],
      ),
    );
  }
}

class _AppearanceStep extends StatelessWidget {
  const _AppearanceStep();
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
    builder: (context, state) {
      final l10n = context.l10n;
      return _StepShell(
        icon: Icons.palette_outlined,
        title: l10n.makeItYours,
        description: l10n.makeItYoursDesc,
        settingsHint: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in <String, String>{
                  'system': l10n.themeSystem,
                  'light': l10n.themeLight,
                  'dark': l10n.themeDark,
                }.entries)
                  TagPill(
                    label: option.value,
                    compact: true,
                    selected: state.themeMode == option.key,
                    onTap: () => context.read<SecurityMutationBloc>().add(
                      SecurityMutationEvent.setThemeMode(option.key),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              l10n.accentColor,
              style: const TextStyle(fontWeight: FontWeight.w700),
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
                  return Semantics(
                    label: '${l10n.accentColor}: ${entry.key}',
                    selected: selected,
                    button: true,
                    child: InkWell(
                      key: ValueKey('onboarding-accent-${entry.key}'),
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
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.appLanguage,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in <String, String>{
                  'system': l10n.languageSystem,
                  'en': l10n.languageEnglish,
                  'ne': l10n.languageNepali,
                }.entries)
                  TagPill(
                    label: option.value,
                    compact: true,
                    selected: state.localeCode == option.key,
                    onTap: () => context.read<SecurityMutationBloc>().add(
                      SecurityMutationEvent.setLocaleCode(option.key),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            OnboardingTokenCard(
              title: l10n.onboardingSampleAccount,
              caption: l10n.onboardingSampleCode,
            ),
          ],
        ),
      );
    },
  );
}

class _SecurityStep extends StatelessWidget {
  const _SecurityStep();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
        builder: (context, state) {
          final l10n = context.l10n;
          return _StepShell(
            icon: Icons.security_rounded,
            title: l10n.setProtection,
            description: l10n.setProtectionDesc,
            settingsHint: true,
            child: Card(
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    title: Text(l10n.requireDeviceAuth),
                    subtitle: Text(
                      l10n.requireDeviceAuthOnboardingSubtitle,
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
                    title: Text(l10n.screenPrivacy),
                    subtitle: Text(localizedScreenPrivacyDescription(l10n)),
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
          );
        },
      );
}

class _StepShell extends StatelessWidget {
  const _StepShell({
    required this.icon,
    required this.title,
    required this.description,
    required this.child,
    this.visual,
    this.settingsHint = false,
  });
  final IconData icon;
  final String title;
  final String description;
  final Widget child;
  final Widget? visual;
  final bool settingsHint;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            icon,
            size: 24,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: const TextStyle(
            fontSize: 32,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -.8,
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
        const SizedBox(height: 24),
        if (visual != null) ...[visual!, const SizedBox(height: 24)],
        child,
        if (settingsHint) ...[
          const SizedBox(height: 24),
          Text(
            context.l10n.onboardingSettingsHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  height: 1.4,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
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
