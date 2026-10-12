import 'package:auth_app/presentation/auth/bloc/auth_bloc.dart';
import 'package:auth_app/presentation/auth/bloc/auth_event.dart';
import 'package:auth_app/presentation/auth/bloc/auth_state.dart';
import 'package:auth_app/ui/core/online_icons_toggle.dart';
import 'package:auth_app/core/l10n/l10n_helpers.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:auth_app/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_event.dart';
import 'package:auth_app/presentation/security/bloc/query/security_query_state.dart';
import 'package:auth_app/ui/core/app_theme.dart';
import 'package:auth_app/ui/core/tag_pill.dart';
import 'package:auth_app/ui/features/onboarding/views/onboarding_token_card.dart';
import 'package:auth_app/ui/features/security/views/security_protection_confirmation.dart';
import 'package:auth_app/ui/features/security/views/app_pin_setting.dart';
import 'package:flutter/material.dart';
import 'package:auth_app/ui/features/security/views/vault_password_setup_screen.dart';
import 'package:auth_app/ui/features/security/views/vault_decrypting_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;
  bool _moving = false;
  bool _securingVault = false;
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
      setState(() => _securingVault = false);
      context.read<AuthBloc>().add(
        AuthEvent.completeOnboarding(
          requestPassword: () async {
            if (!mounted) return null;
            final password = await Navigator.of(context).push<String>(
              MaterialPageRoute(
                builder: (_) => const VaultPasswordSetupScreen(),
              ),
            );
            if (mounted && password != null) {
              setState(() => _securingVault = true);
            }
            return password;
          },
        ),
      );
      return;
    }
    setState(() => _moving = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(_page + 1);
      setState(() => _moving = false);
      return;
    }
    await _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
    if (mounted) setState(() => _moving = false);
  }

  Future<void> _previous() async {
    if (_moving || _page == 0) return;
    setState(() => _moving = true);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(_page - 1);
    } else {
      await _controller.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    }
    if (mounted) setState(() => _moving = false);
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final changingSettings = context.select(
      (SecurityMutationBloc bloc) =>
          bloc.state.status == SecurityMutationStatus.inProgress,
    );
    final settingPassword = context.select(
      (AuthBloc bloc) => bloc.state.status == AuthStatus.settingPassword,
    );
    final busy = changingSettings || settingPassword;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage ||
          previous.onboardingComplete != current.onboardingComplete,
      listener: (context, auth) {
        if (mounted) {
          setState(
            () => _error = auth.errorMessage == null
                ? null
                : localizeMessage(context.l10n, auth.errorMessage),
          );
        }
      },
      child: BlocListener<SecurityMutationBloc, SecurityMutationState>(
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
        child: _securingVault && settingPassword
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
                              onPageChanged: (value) =>
                                  setState(() => _page = value),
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
                                  label: context.l10n.pageOf(
                                    _page + 1,
                                    _pageCount,
                                  ),
                                  child: ExcludeSemantics(
                                    child: Row(
                                      children: [
                                        for (
                                          var index = 0;
                                          index < _pageCount;
                                          index++
                                        ) ...[
                                          if (index > 0)
                                            const SizedBox(width: 8),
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
                                                color: index <= _page
                                                    ? Theme.of(context)
                                                          .colorScheme
                                                          .primary
                                                    : Theme.of(context)
                                                          .colorScheme
                                                          .outlineVariant,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      4,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                if (_error != null) ...[
                                  Semantics(
                                    liveRegion: true,
                                    child: Text(
                                      _error!,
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
                                    if (_page > 0)
                                      TextButton(
                                        onPressed: busy || _moving
                                            ? null
                                            : _previous,
                                        child: Text(context.l10n.back),
                                      ),
                                    if (_page > 0) const SizedBox(width: 8),
                                    Expanded(
                                      child: FilledButton(
                                        key: const ValueKey('onboarding-next'),
                                        onPressed: busy || _moving
                                            ? null
                                            : _next,
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                _page == _pageCount - 1
                                                    ? context.l10n.finishSetup
                                                    : context
                                                          .l10n
                                                          .continueAction,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            if (busy)
                                              SizedBox(
                                                width: 18,
                                                height: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Theme.of(context)
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              )
                                            else
                                              Icon(
                                                _page == _pageCount - 1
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
      child: Column(
        children: [
          _FeatureTile(
            icon: LucideIcons.cloudOff,
            title: l10n.worksOffline,
          ),
          const SizedBox(height: 10),
          _FeatureTile(
            icon: LucideIcons.smartphone,
            title: l10n.deviceProtected,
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
              height: 40,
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
                        width: 40,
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
        child: Card(
          child: Theme(
            data:
                ThemeData.from(
                  colorScheme: Theme.of(context).colorScheme,
                  textTheme: Theme.of(context).textTheme,
                  useMaterial3: true,
                ).copyWith(
                  switchTheme: Theme.of(context).switchTheme,
                  listTileTheme: Theme.of(context).listTileTheme,
                ),
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  title: Text(
                    l10n.requireDeviceAuth,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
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
                AppPinSetting(enabled: state.appPinEnabled),
                const Divider(height: 1),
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
          ),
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
                context.l10n.pageOf(page, _OnboardingScreenState._pageCount),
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

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
  });
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.bodyLarge),
        ),
      ],
    ),
  );
}
