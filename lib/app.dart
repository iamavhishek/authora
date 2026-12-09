import 'package:authora/core/l10n/l10n_helpers.dart';
import 'package:authora/core/router/app_router.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/repositories/tag_repository.dart';
import 'package:authora/data/services/account_access_guard.dart';
import 'package:authora/data/services/opened_transfer_service.dart';
import 'package:authora/l10n/localizations.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_event.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/mutation/authenticator_mutation_event.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/authenticator_query_event.dart';
import 'package:authora/presentation/onboarding/bloc/onboarding_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_bloc.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_event.dart';
import 'package:authora/presentation/security/bloc/mutation/security_mutation_state.dart';
import 'package:authora/presentation/security/bloc/query/security_query_bloc.dart';
import 'package:authora/presentation/security/bloc/query/security_query_event.dart';
import 'package:authora/presentation/security/bloc/query/security_query_state.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_bloc.dart';
import 'package:authora/presentation/tags/bloc/mutation/tag_mutation_event.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_bloc.dart';
import 'package:authora/presentation/tags/bloc/query/tag_query_event.dart';
import 'package:authora/ui/core/app_theme.dart';
import 'package:authora/ui/core/legacy_material_bridge.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_gate.dart';
import 'package:authora/ui/features/security/views/security_gate.dart';
import 'package:authora/ui/features/transfer/views/opened_transfer_gate.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthoraApp extends StatelessWidget {
  const AuthoraApp({
    super.key,
    required this.authenticatorRepository,
    required this.securityRepository,
    required this.accountAccessGuard,
    required this.nativeInteractionTracker,
  });
  final AuthenticatorRepository authenticatorRepository;
  final SecurityRepository securityRepository;
  final AccountAccessGuard accountAccessGuard;
  final NativeInteractionTracker nativeInteractionTracker;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider.value(value: authenticatorRepository),
      RepositoryProvider.value(value: securityRepository),
      RepositoryProvider(create: (_) => TagRepository(authenticatorRepository)),
      RepositoryProvider.value(value: nativeInteractionTracker),
      RepositoryProvider(
        create: (_) {
          final service = OpenedTransferService();
          // File-association handoff is not needed to paint the first frame.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            service.initialize();
          });
          return service;
        },
        dispose: (service) => service.dispose(),
      ),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => TagQueryBloc(context.read<TagRepository>()),
        ),
        BlocProvider(
          create: (context) => TagMutationBloc(context.read<TagRepository>()),
        ),
        BlocProvider(
          create: (_) => AuthenticatorQueryBloc(authenticatorRepository),
        ),
        BlocProvider(
          create: (_) => AuthenticatorMutationBloc(
            authenticatorRepository,
            deviceAuthenticate: securityRepository.authenticate,
          ),
        ),
        BlocProvider(
          create: (_) =>
              SecurityQueryBloc(securityRepository)
                ..add(const SecurityQueryEvent.load()),
        ),
        BlocProvider(create: (_) => SecurityMutationBloc(securityRepository)),
        BlocProvider(
          create: (_) =>
              AuthBloc(securityRepository)..add(const AuthEvent.load()),
        ),
        BlocProvider(
          create: (context) => OnboardingBloc(
            initialSecurity: context.read<SecurityMutationBloc>().state,
          ),
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            previous.isLocked != current.isLocked ||
            previous.secretsAccessible != current.secretsAccessible,
        listener: (context, state) {
          if (state.secretsAccessible) {
            accountAccessGuard.unlock();
          } else {
            accountAccessGuard.lock();
            context.read<TagMutationBloc>().add(const TagMutationEvent.reset());
            context.read<SecurityMutationBloc>().add(
              const SecurityMutationEvent.reset(),
            );
            if (state.isLocked) {
              context.read<AuthenticatorMutationBloc>().add(
                const AuthenticatorMutationEvent.reset(),
              );
            }
          }
          context.read<AuthenticatorQueryBloc>().add(
            state.secretsAccessible
                ? const AuthenticatorQueryEvent.load()
                : const AuthenticatorQueryEvent.clear(),
          );
          context.read<TagQueryBloc>().add(
            state.secretsAccessible
                ? const TagQueryEvent.load()
                : const TagQueryEvent.clear(),
          );
        },
        child: MultiBlocListener(
          listeners: [
            BlocListener<SecurityMutationBloc, SecurityMutationState>(
              listenWhen: (previous, current) =>
                  previous.status != current.status,
              listener: (context, state) {
                if (state.status == SecurityMutationStatus.success) {
                  context.read<SecurityQueryBloc>().add(
                    const SecurityQueryEvent.refresh(),
                  );
                  if (state.operation == SecurityMutationOperation.vaultSetup) {
                    context.read<AuthBloc>().add(const AuthEvent.refresh());
                  }
                } else if (state.status == SecurityMutationStatus.failure) {
                  // A failed transaction may have rolled storage back; make the
                  // UI show the persisted state instead of the attempted one.
                  context.read<SecurityQueryBloc>().add(
                    const SecurityQueryEvent.refresh(),
                  );
                }
              },
            ),
            BlocListener<AuthBloc, AuthState>(
              listenWhen: (previous, current) =>
                  !previous.onboardingComplete && current.onboardingComplete,
              listener: (context, _) => context.read<SecurityQueryBloc>().add(
                const SecurityQueryEvent.refresh(),
              ),
            ),
            BlocListener<SecurityQueryBloc, SecurityQueryState>(
              listenWhen: (previous, current) =>
                  previous.status == SecurityQueryStatus.loaded &&
                  current.status == SecurityQueryStatus.loaded &&
                  (previous.appLockEnabled != current.appLockEnabled ||
                      previous.biometricUnlockEnabled !=
                          current.biometricUnlockEnabled ||
                      previous.vaultPasswordEnabled !=
                          current.vaultPasswordEnabled),
              listener: (context, _) =>
                  context.read<AuthBloc>().add(const AuthEvent.refresh()),
            ),
            BlocListener<SecurityQueryBloc, SecurityQueryState>(
              listenWhen: (previous, current) =>
                  previous.accountSort != current.accountSort ||
                  previous.status != current.status,
              listener: (context, state) => context
                  .read<AuthenticatorQueryBloc>()
                  .add(AuthenticatorQueryEvent.setSort(state.accountSort)),
            ),
          ],
          child: BlocBuilder<SecurityQueryBloc, SecurityQueryState>(
            buildWhen: (previous, current) =>
                previous.themeMode != current.themeMode ||
                previous.accentColor != current.accentColor ||
                previous.deviceAccent != current.deviceAccent ||
                previous.localeCode != current.localeCode,
            builder: (context, state) {
              final deviceAccent =
                  state.accentColor == 'system' && state.deviceAccent != null
                  ? Color(state.deviceAccent!)
                  : null;
              return MaterialApp.router(
                title: 'Authora',
                debugShowCheckedModeBanner: false,
                locale: resolveAppLocale(state.localeCode),
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                theme: AppTheme.light(
                  state.accentColor,
                  deviceAccent: deviceAccent,
                ),
                darkTheme: AppTheme.dark(
                  state.accentColor,
                  deviceAccent: deviceAccent,
                ),
                themeMode: switch (state.themeMode) {
                  'light' => ThemeMode.light,
                  'dark' => ThemeMode.dark,
                  _ => ThemeMode.system,
                },
                routerConfig: appRouter,
                builder: (context, child) => LegacyMaterialBridge(
                  child: TooltipVisibility(
                    // Flutter #192030: offstage tooltip overlays assert on resize.
                    // Keep semantic labels; only suppress macOS debug popups.
                    visible:
                        !(kDebugMode &&
                            !kIsWeb &&
                            defaultTargetPlatform == TargetPlatform.macOS),
                    child: SecurityGate(
                      child: OnboardingGate(
                        child: OpenedTransferGate(
                          child: child ?? const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
