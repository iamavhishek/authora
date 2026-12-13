import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_bloc.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_event.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_state.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_segmented.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:authora/ui/core/online_icons_toggle.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_token_card.dart';
import 'package:authora/ui/features/security/views/device_lock_builder.dart';
import 'package:authora/ui/features/security/views/device_lock_notice.dart';
import 'package:authora/ui/features/security/views/security_protection_confirmation.dart';
import 'package:authora/ui/features/security/views/vault_decrypting_screen.dart';
import 'package:authora/ui/features/security/views/vault_password_setup_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool _moving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<String?> _requestPassword() {
    if (!mounted) return Future<String?>.value();
    return Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const VaultPasswordSetupScreen()),
    );
  }

  Future<void> _goTo(int page) async {
    if (_moving) return;
    setState(() => _moving = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
      if (mounted) setState(() => _moving = false);
      return;
    }
    await _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
    if (mounted) setState(() => _moving = false);
  }

  void _next(OnboardingState state) {
    if (state.blocked || _moving) return;
    if (state.page == OnboardingBloc.pageCount - 1) {
      context.read<SecurityMutationBloc>().add(
        SecurityMutationEvent.createVaultPassword(
          requestPassword: _requestPassword,
        ),
      );
      return;
    }
    _goTo(state.page + 1);
  }

  void _previous(OnboardingState state) {
    if (state.blocked || _moving || state.page == 0) return;
    _goTo(state.page - 1);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OnboardingBloc>().state;
    final l10n = context.l10n;
    final error = state.securityMessage == null
        ? null
        : localizeMessage(l10n, state.securityMessage);
    final disabled = state.blocked || _moving;
    return BlocListener<SecurityMutationBloc, SecurityMutationState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          previous.operation != current.operation,
      listener: (context, mutation) => context.read<OnboardingBloc>().add(
        OnboardingEvent.securityChanged(mutation),
      ),
      child: state.isFinishing
          ? const VaultDecryptingScreen(securing: true)
          : Scaffold(
              body: SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Space.s3,
                            Space.s1,
                            Space.s1,
                            0,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: Sizes.touchMin,
                            ),
                            child: Row(
                              children: [
                                Semantics(
                                  label: l10n.pageOf(
                                    state.page + 1,
                                    OnboardingBloc.pageCount,
                                  ),
                                  child: ExcludeSemantics(
                                    child: Row(
                                      spacing: Space.s1,
                                      children: [
                                        for (
                                          var index = 0;
                                          index < OnboardingBloc.pageCount;
                                          index++
                                        )
                                          AnimatedContainer(
                                            duration:
                                                MediaQuery.disableAnimationsOf(
                                                  context,
                                                )
                                                ? Duration.zero
                                                : Motion.base,
                                            curve: Motion.easeOut,
                                            width: index == state.page
                                                ? Space.s3
                                                : Space.s1,
                                            height: Space.s1,
                                            decoration: BoxDecoration(
                                              color: index == state.page
                                                  ? Theme.of(
                                                      context,
                                                    ).colorScheme.primary
                                                  : Theme.of(
                                                          context,
                                                        )
                                                        .colorScheme
                                                        .outlineVariant,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    Radii.full,
                                                  ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (state.page < OnboardingBloc.pageCount - 1)
                                  TextButton(
                                    key: const ValueKey('onboarding-skip'),
                                    onPressed: disabled
                                        ? null
                                        : () => _goTo(
                                            OnboardingBloc.pageCount - 1,
                                          ),
                                    child: Text(l10n.skipAction),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          child: PageView(
                            controller: _controller,
                            physics: const NeverScrollableScrollPhysics(),
                            onPageChanged: (value) => context
                                .read<OnboardingBloc>()
                                .add(OnboardingEvent.pageChanged(value)),
                            children: const [
                              _WelcomeStep(),
                              _PrivacyStep(),
                              _AppearanceStep(),
                              _SecurityStep(),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            Space.s3,
                            Space.s2,
                            Space.s3,
                            Space.s3,
                          ),
                          child: Column(
                            children: [
                              if (error != null) ...[
                                Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    error,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .error,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              Row(
                                children: [
                                  if (state.page > 0)
                                    OutlinedButton(
                                      onPressed: disabled
                                          ? null
                                          : () => _previous(state),
                                      child: Text(context.l10n.back),
                                    ),
                                  if (state.page > 0) const SizedBox(width: 8),
                                  Expanded(
                                    child: FilledButton(
                                      key: const ValueKey('onboarding-next'),
                                      onPressed: disabled
                                          ? null
                                          : () => _next(state),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              state.page ==
                                                      OnboardingBloc.pageCount -
                                                          1
                                                  ? context.l10n.finishSetup
                                                  : context.l10n.continueAction,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          if (state.blocked)
                                            SizedBox(
                                              width: 18,
                                              height: 18,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Theme.of(
                                                  context,
                                                ).colorScheme.onSurfaceVariant,
                                              ),
                                            )
                                          else
                                            Icon(
                                              state.page ==
                                                      OnboardingBloc.pageCount -
                                                          1
                                                  ? LucideIcons.check
                                                  : LucideIcons.arrowRight,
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
      page: 1,
      icon: LucideIcons.keyRound,
      title: l10n.welcomeTitle,
      description: l10n.welcomeDesc,
      visual: OnboardingTokenCard(
        title: l10n.onboardingSampleAccount,
        caption: l10n.onboardingSampleCode,
      ),
      child: const SizedBox.shrink(),
    );
  }
}

class _PrivacyStep extends StatelessWidget {
  const _PrivacyStep();
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StepShell(
      page: 2,
      icon: LucideIcons.shield,
      title: l10n.privateByDesign,
      description: l10n.privateByDesignDesc,
      child: AppGroup(
        children: [
          AppTile.info(
            icon: LucideIcons.cloudOff,
            title: l10n.worksOffline,
            subtitle: l10n.worksOfflineSubtitle,
          ),
          AppTile.info(
            icon: LucideIcons.smartphone,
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
        page: 3,
        icon: LucideIcons.palette,
        title: l10n.makeItYours,
        description: l10n.makeItYoursDesc,
        settingsHint: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(l10n.appTheme),
            AppSegmented<String>(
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
            const SizedBox(height: AppSpace.xl),
            AppSectionHeader(l10n.accentColor),
            _AccentGrid(
              selected: state.accentColor,
              label: l10n.accentColor,
              showMore: l10n.showMoreColors,
              showLess: l10n.showLessColors,
              onSelect: (name) => context.read<SecurityMutationBloc>().add(
                SecurityMutationEvent.setAccentColor(name),
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            AppSectionHeader(l10n.appLanguage),
            AppSegmented<String>(
              segments: [
                AppSegment(value: 'system', label: l10n.languageSystem),
                AppSegment(value: 'en', label: l10n.languageEnglish),
                AppSegment(value: 'ne', label: l10n.languageNepali),
              ],
              selected: state.localeCode,
              onChanged: (value) => context.read<SecurityMutationBloc>().add(
                SecurityMutationEvent.setLocaleCode(value),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Six accents in an even grid; the rest sit behind "Show more colors".
class _AccentGrid extends StatefulWidget {
  const _AccentGrid({
    required this.selected,
    required this.label,
    required this.showMore,
    required this.showLess,
    required this.onSelect,
  });

  final String selected;
  final String label;
  final String showMore;
  final String showLess;
  final ValueChanged<String> onSelect;

  @override
  State<_AccentGrid> createState() => _AccentGridState();
}

class _AccentGridState extends State<_AccentGrid> {
  static const _collapsedCount = 6;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entries = AppTheme.accentColors.entries.toList();
    final visible = entries.take(_all ? entries.length : _collapsedCount);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GridView.count(
          crossAxisCount: 6,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Space.s1,
          crossAxisSpacing: Space.s1,
          children: [
            for (final entry in visible)
              Semantics(
                label: '${widget.label}: ${entry.key}',
                selected: widget.selected == entry.key,
                button: true,
                child: InkWell(
                  key: ValueKey('onboarding-accent-${entry.key}'),
                  onTap: () => widget.onSelect(entry.key),
                  customBorder: const CircleBorder(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: entry.value,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.selected == entry.key
                            ? scheme.onSurface
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: widget.selected == entry.key
                        ? const Icon(LucideIcons.check, color: Colors.white)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        TextButton(
          onPressed: () => setState(() => _all = !_all),
          child: Text(_all ? widget.showLess : widget.showMore),
        ),
      ],
    );
  }
}

class _SecurityStep extends StatelessWidget {
  const _SecurityStep();
  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
    builder: (context, state) {
      final l10n = context.l10n;
      return _StepShell(
        page: 4,
        icon: LucideIcons.shieldCheck,
        title: l10n.setProtection,
        description: l10n.setProtectionDesc,
        settingsHint: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DeviceLockBuilder(
              builder: (context, hasDeviceLock) => AppGroup(
                footer: l10n.appLockExplanation,
                footerKey: const ValueKey('onboarding-app-lock-explanation'),
                children: [
                  // With no screen lock there is nothing to turn on, so the
                  // switch is hidden until one exists.
                  if (hasDeviceLock || state.appLockEnabled)
                    AppTile.toggle(
                      icon: LucideIcons.lock,
                      title: l10n.requireDeviceAuth,
                      subtitle: l10n.requireDeviceAuthOnboardingSubtitle,
                      value: state.appLockEnabled,
                      onChanged: (value) => changeSecurityProtection(
                        context,
                        protection: SecurityProtection.deviceAuthentication,
                        enabled: value,
                      ),
                    ),
                ],
              ),
            ),
            DeviceLockNotice(show: !state.appLockEnabled),
            const SizedBox(height: AppSpace.xl),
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
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _StepShell extends StatelessWidget {
  const _StepShell({
    required this.page,
    required this.icon,
    required this.title,
    required this.description,
    required this.child,
    this.visual,
    this.settingsHint = false,
  });
  final int page;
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
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: Sizes.controlLg + Space.s2,
            height: Sizes.controlLg + Space.s2,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(
              icon,
              size: Sizes.iconLg,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: Space.s2),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: Space.s2),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        ?visual,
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
