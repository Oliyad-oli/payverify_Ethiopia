import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/login_screen.dart';
import '../../features/business_registration/register_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/shell/role_shell_screen.dart';
import '../../features/splash/splash_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String app = '/app';
  static const String ownerHome = '/app/owner';
  static const String managerHome = '/app/manager';
  static const String cashierHome = '/app/cashier';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => _fadePage(state, const SplashScreen()),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) =>
            _fadePage(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: 'login',
        pageBuilder: (context, state) => _fadePage(state, const LoginScreen()),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: 'register',
        pageBuilder: (context, state) =>
            _fadePage(state, const RegisterScreen()),
      ),
      GoRoute(
        path: AppRoutes.ownerHome,
        name: 'owner-home',
        pageBuilder: (context, state) =>
            _fadePage(state, const RoleShellScreen()),
      ),
      GoRoute(
        path: AppRoutes.managerHome,
        name: 'manager-home',
        pageBuilder: (context, state) =>
            _fadePage(state, const RoleShellScreen()),
      ),
      GoRoute(
        path: AppRoutes.cashierHome,
        name: 'cashier-home',
        pageBuilder: (context, state) =>
            _fadePage(state, const RoleShellScreen()),
      ),
      GoRoute(
        path: AppRoutes.app,
        redirect: (context, state) => AppRoutes.login,
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Page not found: ${state.uri}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    ),
  );
});

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      );
    },
  );
}
