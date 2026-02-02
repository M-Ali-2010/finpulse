import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:finpulse/data/local/hive_service.dart';

import 'package:finpulse/presentation/screens/onboarding/onboarding_screen.dart';
import 'package:finpulse/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:finpulse/presentation/screens/transactions/transactions_screen.dart';
import 'package:finpulse/presentation/screens/analytics/analytics_screen.dart';
import 'package:finpulse/presentation/screens/budget/budget_setup_screen.dart';
import 'package:finpulse/presentation/screens/settings/settings_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    redirect: _handleRedirect,
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => const TransactionsScreen(),
      ),
      GoRoute(
        path: '/analytics',
        builder: (context, state) => const AnalyticsScreen(),
      ),
      GoRoute(
        path: '/budget-setup',
        builder: (context, state) => const BudgetSetupScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );

  static Future<String?> _handleRedirect(
      BuildContext context,
      GoRouterState state,
      ) async {
    final bool seenOnboarding = HiveService.hasCompletedOnboarding();
    final bool goingToOnboarding = state.uri.path == '/onboarding';

    if (!seenOnboarding && !goingToOnboarding) {
      return '/onboarding';
    }

    if (seenOnboarding && goingToOnboarding) {
      return '/';
    }

    return null;
  }
}