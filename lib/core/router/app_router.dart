import 'package:authora/core/router/route_names.dart';
import 'package:authora/core/router/route_paths.dart';
import 'package:authora/core/security/native_interaction_tracker.dart';
import 'package:authora/data/repositories/account_transfer_repository.dart';
import 'package:authora/data/repositories/authenticator_repository.dart';
import 'package:authora/data/repositories/security_repository.dart';
import 'package:authora/data/services/opened_transfer_service.dart';
import 'package:authora/data/services/transfer_file_service.dart';
import 'package:authora/presentation/auth/bloc/auth_bloc.dart';
import 'package:authora/presentation/authenticator/bloc/query/account_details_query_bloc.dart';
import 'package:authora/presentation/transfer/bloc/mutation/transfer_mutation_bloc.dart';
import 'package:authora/presentation/transfer/bloc/query/transfer_query_bloc.dart';
import 'package:authora/presentation/trash/bloc/query/trash_query_bloc.dart';
import 'package:authora/presentation/trash/bloc/query/trash_query_event.dart';
import 'package:authora/ui/core/design/app_shell.dart';
import 'package:authora/ui/features/add_account/views/add_account_sheet.dart';
import 'package:authora/ui/features/add_account/views/edit_account_page.dart';
import 'package:authora/ui/features/home/views/home_screen.dart';
import 'package:authora/ui/features/settings/views/about_settings_page.dart';
import 'package:authora/ui/features/settings/views/appearance_settings_page.dart';
import 'package:authora/ui/features/settings/views/codes_display_settings_page.dart';
import 'package:authora/ui/features/settings/views/data_settings_page.dart';
import 'package:authora/ui/features/settings/views/language_settings_page.dart';
import 'package:authora/ui/features/settings/views/privacy_settings_page.dart';
import 'package:authora/ui/features/settings/views/security_settings_page.dart';
import 'package:authora/ui/features/settings/views/settings_screen.dart';
import 'package:authora/ui/features/tags/views/tags_screen.dart';
import 'package:authora/ui/features/transfer/views/account_transfer_screen.dart';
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

final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.home,
  routes: [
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
              name: RouteNames.tags,
              path: RoutePaths.tags,
              builder: (context, state) => const TagsScreen(),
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
                    BlocProvider(create: (_) => TransferQueryBloc(repository)),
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
      name: RouteNames.securitySettings,
      path: RoutePaths.securitySettings,
      builder: (context, state) => const SecuritySettingsPage(),
    ),
    GoRoute(
      name: RouteNames.privacySettings,
      path: RoutePaths.privacySettings,
      builder: (context, state) => const PrivacySettingsPage(),
    ),
    GoRoute(
      name: RouteNames.codesDisplaySettings,
      path: RoutePaths.codesDisplaySettings,
      builder: (context, state) => const CodesDisplaySettingsPage(),
    ),
    GoRoute(
      name: RouteNames.appearanceSettings,
      path: RoutePaths.appearanceSettings,
      builder: (context, state) => const AppearanceSettingsPage(),
    ),
    GoRoute(
      name: RouteNames.languageSettings,
      path: RoutePaths.languageSettings,
      builder: (context, state) => const LanguageSettingsPage(),
    ),
    GoRoute(
      name: RouteNames.dataSettings,
      path: RoutePaths.dataSettings,
      builder: (context, state) => const DataSettingsPage(),
    ),
    GoRoute(
      name: RouteNames.aboutSettings,
      path: RoutePaths.aboutSettings,
      builder: (context, state) => const AboutSettingsPage(),
    ),
    GoRoute(
      name: RouteNames.trash,
      path: RoutePaths.trash,
      builder: (context, state) => buildTrashRoute(context),
    ),
    GoRoute(
      name: RouteNames.addAccount,
      path: RoutePaths.addAccount,
      builder: (context, state) => switch (state.uri.queryParameters['mode']) {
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
          create: (_) =>
              AccountDetailsQueryBloc(context.read<AuthenticatorRepository>())
                ..add(AccountDetailsRequested(accountId)),
          child: EditAccountPage(accountId: accountId),
        );
      },
    ),
  ],
);
