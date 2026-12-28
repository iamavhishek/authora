import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/router/route_paths.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/account_transfer_repository.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/opened_transfer_service.dart';
import 'package:authora/data/services/transfer_file_service.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/auth/bloc/auth_state.dart';
import 'package:authora/presentation/authenticator/bloc/query/account_details_query_bloc.dart';
import 'package:authora/presentation/transfer/bloc/mutation/transfer_mutation_bloc.dart';
import 'package:authora/presentation/transfer/bloc/query/transfer_query_bloc.dart';
import 'package:authora/presentation/trash/bloc/query/trash_query_bloc.dart';
import 'package:authora/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:authora/ui/core/design/app_shell.dart';
import 'package:authora/ui/features/add_account/views/add_account_sheet.dart';
import 'package:authora/ui/features/add_account/views/edit_account_page.dart';
import 'package:authora/ui/features/home/views/home_screen.dart';
import 'package:authora/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:authora/ui/features/security/views/security_gate.dart';
import 'package:authora/ui/features/security/views/vault_password_setup_screen.dart';
import 'package:authora/ui/features/settings/views/settings_screen.dart';
import 'package:authora/ui/features/tags/views/tags_screen.dart';
import 'package:authora/ui/features/transfer/views/account_transfer_screen.dart';
import 'package:authora/ui/features/transfer/views/opened_transfer_gate.dart';
import 'package:authora/ui/features/trash/views/trash_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Builds the Trash route. The BLoC is created inside [BlocProvider.create]
/// so a rebuild of the route never leaks a throwaway instance, while the
/// initial load still only happens when secrets are accessible.
Widget buildTrashRoute(BuildContext context) {
  final security = context.read<AuthBloc>().state;
  final repository = context.read<AuthenticatorRepository>();
  return BlocProvider(
    create: (_) {
      final bloc = TrashQueryBloc(repository);
      if (security.secretsAccessible) {
        bloc.add(const TrashQueryEvent.load());
      }
      return bloc;
    },
    child: const TrashScreen(),
  );
}

/// First-run setup. Reached only through [onboardingRedirect].
final List<RouteBase> onboardingRoutes = [
  GoRoute(
    name: RouteNames.onboarding,
    path: RoutePaths.onboarding,
    builder: (context, state) => const OnboardingScreen(),
  ),
  GoRoute(
    name: RouteNames.createPassword,
    path: RoutePaths.createPassword,
    builder: (context, state) => const VaultPasswordSetupScreen(),
  ),
];

/// Sends a new install to setup, and everyone else away from it.
String? onboardingRedirect(BuildContext context, GoRouterState state) {
  final auth = context.read<AuthBloc>().state;
  final inSetup = state.matchedLocation.startsWith(RoutePaths.onboarding);
  if (auth.page == AuthPage.onboarding && !inSetup) {
    return RoutePaths.onboarding;
  }
  if (auth.onboardingComplete && inSetup) return RoutePaths.home;
  return null;
}

/// Runs [onboardingRedirect] again when setup starts or finishes.
class OnboardingRedirectListener extends StatelessWidget {
  const OnboardingRedirectListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listenWhen: (previous, current) =>
        previous.page != current.page ||
        previous.onboardingComplete != current.onboardingComplete,
    listener: (context, state) {
      final router = GoRouter.of(context);
      final inSetup = router.routerDelegate.currentConfiguration.uri.path
          .startsWith(RoutePaths.onboarding);
      if (inSetup
          ? state.onboardingComplete
          : state.page == AuthPage.onboarding) {
        router.refresh();
      }
    },
    child: child,
  );
}

/// The only router, and the only owner of navigators.
///
/// The outer [ShellRoute] is the security gate. Every page, sheet and dialog
/// lives inside it, so the lock screen covers all of them and they are still
/// there after unlocking. Only the gate's own password prompts open above it.
final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.home,
  redirect: onboardingRedirect,
  routes: [
    ShellRoute(
      builder: (context, state, child) => OnboardingRedirectListener(
        child: SecurityGate(child: OpenedTransferGate(child: child)),
      ),
      routes: [
        ...onboardingRoutes,
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              AppShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: RouteNames.home,
                  path: RoutePaths.home,
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: RouteNames.transfer,
                  path: RoutePaths.transfer,
                  builder: (context, state) {
                    final query = context.read<AuthBloc>();
                    final repository = AccountTransferRepository(
                      accounts: context.read<AuthenticatorRepository>(),
                      security: context.read<SecurityRepository>(),
                      files: TransferFileService(
                        context.read<NativeInteractionTracker>(),
                        openedFiles: context.read<OpenedTransferService>(),
                      ),
                      waitForAccess: () async {
                        if (!query.state.secretsAccessible) {
                          await query.stream
                              .firstWhere((state) => state.secretsAccessible)
                              .timeout(const Duration(seconds: 5));
                        }
                      },
                    );
                    return MultiBlocProvider(
                      providers: [
                        BlocProvider(
                          create: (_) => TransferQueryBloc(repository),
                        ),
                        BlocProvider(
                          create: (_) => TransferMutationBloc(repository),
                        ),
                      ],
                      child: const AccountTransferScreen(),
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  name: RouteNames.settings,
                  path: RoutePaths.settings,
                  builder: (context, state) => const SettingsScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          name: RouteNames.tags,
          path: RoutePaths.tags,
          builder: (context, state) => const TagsScreen(),
        ),
        GoRoute(
          name: RouteNames.trash,
          path: RoutePaths.trash,
          builder: (context, state) => buildTrashRoute(context),
        ),
        GoRoute(
          name: RouteNames.addAccount,
          path: RoutePaths.addAccount,
          builder: (context, state) =>
              switch (state.uri.queryParameters['mode']) {
                'scan' => const AddAccountSheet.scan(),
                'manual' => const AddAccountSheet.manual(),
                'gallery' => AddAccountSheet.gallery(
                  galleryImagePath: state.extra as String?,
                ),
                _ => const AddAccountSheet.manual(),
              },
        ),
        GoRoute(
          name: RouteNames.editAccount,
          path: RoutePaths.editAccount,
          builder: (context, state) {
            final accountId = state.pathParameters['id']!;
            return BlocProvider(
              create: (_) => AccountDetailsQueryBloc(
                context.read<AuthenticatorRepository>(),
              )..add(AccountDetailsRequested(accountId)),
              child: EditAccountPage(accountId: accountId),
            );
          },
        ),
      ],
    ),
  ],
);
