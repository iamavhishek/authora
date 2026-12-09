import 'package:authora/core/l10n/l10n_helpers.dart';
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
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/design/design_tokens.dart';
import 'package:authora/ui/core/online_icons_toggle.dart';
import 'package:authora/ui/core/tag_pill.dart';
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
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                          child: Column(
                            children: [
                              Semantics(
                                label: l10n.pageOf(
                                  state.page + 1,
                                  OnboardingBloc.pageCount,
                                ),
                                child: ExcludeSemantics(
                                  child: Row(
                                    children: [
                                      for (
                                        var index = 0;
                                        index < OnboardingBloc.pageCount;
                                        index++
                                      ) ...[
                                        if (index > 0) const SizedBox(width: 8),
                                        Expanded(
                                          child: AnimatedContainer(
                                            duration:
                                                MediaQuery.disableAnimationsOf(
                                                  context,
                                                )
                                                ? Duration.zero
                                                : const Duration(
                                                    milliseconds: 180,
                                                  ),
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: index <= state.page
                                                  ? Theme.of(
                                                      context,
                                                    ).colorScheme.primary
                                                  : Theme.of(
                                                          context,
                                                        )
                                                        .colorScheme
                                                        .outlineVariant,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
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
                                    TextButton(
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
            const SizedBox(height: AppSpace.xl),
            AppSectionHeader(l10n.accentColor),
            Wrap(
              spacing: AppSpace.md,
              runSpacing: AppSpace.md,
              children: [
                for (final entry in AppTheme.accentColors.entries)
                  Builder(
                    builder: (context) {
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
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: entry.value,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? Theme.of(context).colorScheme.onSurface
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: selected
                                ? const Icon(
                                    LucideIcons.check,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.xl),
            AppSectionHeader(l10n.appLanguage),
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
          ],
        ),
      );
    },
  );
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                context.l10n.pageOf(page, OnboardingBloc.pageCount),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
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
