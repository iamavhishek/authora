import 'package:go_router/go_router.dart';

import 'package:auth_app/ui/features/home/views/home_screen.dart';
import 'package:auth_app/ui/features/settings/views/settings_screen.dart';
import 'package:auth_app/core/router/route_names.dart';
import 'package:auth_app/core/router/route_paths.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: RoutePaths.home,
  routes: [
    GoRoute(
      name: RouteNames.home,
      path: RoutePaths.home,
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      name: RouteNames.settings,
      path: RoutePaths.settings,
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
