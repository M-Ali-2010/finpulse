import 'package:go_router/go_router.dart';
import 'package:finpulse/presentation/screens/dashboard/dashboard_screen.dart';
import 'package:finpulse/presentation/screens/transactions/transactions_screen.dart';
import 'package:finpulse/presentation/screens/analytics/analytics_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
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
    ],
  );
}
