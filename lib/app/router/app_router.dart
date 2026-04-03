import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:scanner_mobile_app/features/history/presentation/screens/history_screen.dart';
import 'package:scanner_mobile_app/features/permission/presentation/permission_screen.dart';
import 'package:scanner_mobile_app/features/scan/presentation/screens/scan_screen.dart';
import 'package:scanner_mobile_app/features/splash/presentation/splash_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: SplashScreen.route,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: SplashScreen.route,
        pageBuilder: (context, state) => _buildFadePage(
          state,
          const SplashScreen(),
        ),
      ),
      GoRoute(
        path: PermissionScreen.route,
        pageBuilder: (context, state) => _buildSlidePage(
          state,
          const PermissionScreen(),
        ),
      ),
      GoRoute(
        path: ScanScreen.route,
        pageBuilder: (context, state) => _buildFadePage(
          state,
          const ScanScreen(),
        ),
      ),
      GoRoute(
        path: HistoryScreen.route,
        pageBuilder: (context, state) => _buildSlidePage(
          state,
          const HistoryScreen(),
        ),
      ),
    ],
  );
});

CustomTransitionPage<void> _buildFadePage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 400),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

CustomTransitionPage<void> _buildSlidePage(
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    transitionsBuilder: (context, animation, secondaryAnimation, child) => SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: child,
    ),
  );
}
