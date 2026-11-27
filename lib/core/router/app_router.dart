import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papaja/screens/crew_dashboard_screen.dart';
import 'package:papaja/screens/crew_timer_category_screen.dart';
import 'package:papaja/screens/manager_dashboard_screen.dart';
import 'package:papaja/screens/role_selection_screen.dart';
import 'package:papaja/screens/timer_list_screen.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const crew = '/crew';
  static const crewTimers = '/crew/timers';
  static const meatTimers = '/crew/timers/meat';
  static const stickerTimers = '/crew/timers/stickers';
  static const manager = '/manager';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _transitionPage(
          key: state.pageKey,
          child: const RoleSelectionScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.crew,
        pageBuilder: (context, state) => _transitionPage(
          key: state.pageKey,
          child: const CrewDashboardScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.crewTimers,
        pageBuilder: (context, state) => _transitionPage(
          key: state.pageKey,
          child: const CrewTimerCategoryScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.meatTimers,
        pageBuilder: (context, state) => _transitionPage(
          key: state.pageKey,
          child: const TimerListScreen(group: TimerGroup.meat),
        ),
      ),
      GoRoute(
        path: AppRoutes.stickerTimers,
        pageBuilder: (context, state) => _transitionPage(
          key: state.pageKey,
          child: const TimerListScreen(group: TimerGroup.stickers),
        ),
      ),
      GoRoute(
        path: AppRoutes.manager,
        pageBuilder: (context, state) => _transitionPage(
          key: state.pageKey,
          child: const ManagerDashboardScreen(),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

CustomTransitionPage<void> _transitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 420),
    reverseTransitionDuration: const Duration(milliseconds: 320),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      final slide = Tween<Offset>(
        begin: const Offset(0.045, 0.02),
        end: Offset.zero,
      ).animate(curved);
      final scale = Tween<double>(begin: 0.985, end: 1).animate(curved);

      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: slide,
          child: ScaleTransition(scale: scale, child: child),
        ),
      );
    },
  );
}
