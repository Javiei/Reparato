import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/common/auth_wrapper.dart';
import '../screens/auth/login_screen.dart';
import '../screens/dashboard/dashboard_screen.dart';
import '../screens/jobs/job_request_screen.dart';
import '../screens/jobs/active_job_screen.dart';
import '../screens/earnings/earnings_screen.dart';
import '../screens/profile/provider_profile_screen.dart';
import '../providers/auth_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) {
      final user = authState.value;
      final bool loggingIn = state.matchedLocation == '/login';

      // If user is not logged in, they must be on the login screen
      if (user == null) {
        return loggingIn ? null : '/login';
      }

      // If user is logged in and trying to access login, send to dashboard
      if (loggingIn) {
        return '/dashboard';
      }

      // Root path handled by AuthWrapper (optional, could redirect to dashboard)
      if (state.matchedLocation == '/') {
        return '/dashboard';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const AuthWrapper()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/job-request',
        builder: (context, state) => const JobRequestScreen(),
      ),
      GoRoute(
        path: '/active-job',
        builder: (context, state) => const ActiveJobScreen(),
      ),
      GoRoute(
        path: '/earnings',
        builder: (context, state) => const EarningsScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProviderProfileScreen(),
      ),
    ],
  );
});
