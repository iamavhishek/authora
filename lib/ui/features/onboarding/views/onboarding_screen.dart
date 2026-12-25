import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/route_names.dart';
import 'package:authora/design_system/tokens.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_bloc.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_event.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_state.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/ui/core/design/app_group.dart';
import 'package:authora/ui/core/design/app_segmented.dart';
import 'package:authora/ui/core/design/app_section_header.dart';
import 'package:authora/ui/core/design/app_spinner.dart';
import 'package:authora/ui/core/design/app_tile.dart';
import 'package:authora/ui/core/online_icons_toggle.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_token_card.dart';
import 'package:authora/ui/features/security/views/device_lock_builder.dart';
import 'package:authora/ui/features/security/views/device_lock_notice.dart';
import 'package:authora/ui/features/security/views/security_protection_confirmation.dart';
import 'package:authora/ui/features/security/views/vault_decrypting_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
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
    return context.pushNamed<String>(RouteNames.createPassword);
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
      // The steps stay mounted while the vault is secured, so cancelling the
      // password returns to the same step.
      child: Stack(
        fit: StackFit.expand,
        children: [
          Offstage(
            offstage: state.isFinishing,
            child: PopScope(
              // Back goes one step back, like the Back button on the page.
              canPop: state.page == 0,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _previous(state);
              },
              child: Scaffold(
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
                                  Expanded(
                                    child: _Progress(page: state.page),
                                  ),
                                  const SizedBox(width: Space.s2),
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
                                _PreferencesStep(),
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
                                    if (state.page > 0)
                                      const SizedBox(width: 8),
                                    Expanded(
                                      child: FilledButton(
                                        key: const ValueKey('onboarding-next'),
                                        onPressed: disabled
                                            ? null
                                            : () => _next(state),
                                        child: state.blocked
                                            ? const AppSpinner()
                                            : Text(
                                                state.page ==
                                                        OnboardingBloc
                                                                .pageCount -
                                                            1
                                                    ? l10n.finishSetup
                                                    : l10n.continueAction,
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
            ),
          ),
          if (state.isFinishing) const VaultDecryptingScreen(securing: true),
        ],
      ),
    );
  }
}

/// How far along setup is, as one filled segment per finished step.
class _Progress extends StatelessWidget {
  const _Progress({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.pageOf(page + 1, OnboardingBloc.pageCount),
    child: Row(
      spacing: Space.s1,
      children: [
        for (var index = 0; index < OnboardingBloc.pageCount; index++)
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: index <= page
                    ? context.scheme.primary
                    : context.scheme.outlineVariant,
                borderRadius: BorderRadius.circular(Radii.full),
              ),
              child: const SizedBox(height: Space.s1 / 2),
            ),
          ),
      ],
    ),
  );
}

/// Shows the product itself, then the two facts that make it safe to trust.
class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep();
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _StepShell(
      title: l10n.welcomeTitle,
      description: l10n.welcomeDesc,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.s3,
        children: [
          OnboardingTokenCard(
            title: l10n.onboardingSampleAccount,
            caption: l10n.onboardingSampleCode,
          ),
          AppGroup(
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
        ],
      ),
    );
  }
}

/// Language comes first: the rest of setup should be readable.
class _PreferencesStep extends StatelessWidget {
  const _PreferencesStep();
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
        builder: (context, state) {
          final l10n = context.l10n;
          final mutation = context.read<SecurityMutationBloc>();
          return _StepShell(
            title: l10n.makeItYours,
            description: l10n.makeItYoursDesc,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSectionHeader(l10n.appLanguage),
                AppSegmented<String>(
                  segments: [
                    AppSegment(value: 'system', label: l10n.languageSystem),
                    AppSegment(value: 'en', label: l10n.languageEnglish),
                    AppSegment(value: 'ne', label: l10n.languageNepali),
                  ],
                  selected: state.localeCode,
                  onChanged: (value) =>
                      mutation.add(SecurityMutationEvent.setLocaleCode(value)),
                ),
                const SizedBox(height: Space.s3),
                AppSectionHeader(l10n.appTheme),
                AppSegmented<String>(
                  segments: [
                    AppSegment(value: 'system', label: l10n.themeSystem),
                    AppSegment(value: 'light', label: l10n.themeLight),
                    AppSegment(value: 'dark', label: l10n.themeDark),
                  ],
                  selected: state.themeMode,
                  onChanged: (value) =>
                      mutation.add(SecurityMutationEvent.setThemeMode(value)),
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
        title: l10n.setProtection,
        description: l10n.setProtectionDesc,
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
            const SizedBox(height: Space.s3),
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
    required this.title,
    required this.description,
    required this.child,
  });
  final String title;
  final String description;
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      Space.s3,
      Space.s3,
      Space.s3,
      Space.s2,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: context.text.headlineLarge),
        ),
        const SizedBox(height: Space.s1),
        Text(
          description,
          style: context.text.bodyLarge?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: Space.s3),
        child,
      ],
    ),
  );
}
