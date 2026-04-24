import 'package:go_router/go_router.dart';

import '../../views/accidents/accidents_screen.dart';
import '../../views/dashboard/dashboard_screen.dart';
import '../../views/establishments/establishment_detail_screen.dart';
import '../../views/establishments/establishments_screen.dart';
import '../constants/app_routes.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.homePath,
  routes: <RouteBase>[
    GoRoute(
      path: AppRoutes.homePath,
      name: AppRoutes.homeName,
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: AppRoutes.accidentsPath,
      name: AppRoutes.accidentsName,
      builder: (context, state) => const AccidentsScreen(),
    ),
    GoRoute(
      path: AppRoutes.establishmentsPath,
      name: AppRoutes.establishmentsName,
      builder: (context, state) => const EstablishmentsScreen(),
    ),
    GoRoute(
      path: AppRoutes.establishmentDetailPath,
      name: AppRoutes.establishmentDetailName,
      builder: (context, state) {
        final String id = state.pathParameters['id'] ?? '';
        return EstablishmentDetailScreen(id: id);
      },
    ),
  ],
);