import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/dashboard/presentation/screens/farmer_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/buyer_dashboard_screen.dart';
import '../../features/dashboard/presentation/screens/transporter_dashboard_screen.dart';
import '../../features/marketplace/presentation/screens/add_listing_screen.dart';

// Provides the GoRouter
final routerProvider = Provider<GoRouter>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(authRepository.authStateChanges),
    redirect: (context, state) async {
      final isLoggedIn = authRepository.currentUser != null;
      final isLoggingIn = state.uri.path == '/login';
      final isSigningUp = state.uri.path == '/signup';
      final isSelectingRole = state.uri.path == '/role-selection';

      // 1. Not logged in -> Redirect to Login
      if (!isLoggedIn) {
        if (isLoggingIn || isSigningUp) return null;
        return '/login';
      }

      // 2. Logged in -> Check Role 
      // Simplified: We assume if you're on a specific dashboard route, you're fine (or we could strictly valid role vs route)
      // But for now, we just want to route from general paths to specific dashboards
      
      if (isLoggedIn) {
        // If coming from login or root, verify role and route
        if (state.uri.path == '/' || isLoggingIn || isSigningUp) {
             final profile = await authRepository.getProfile();
             final role = profile?['role'];
             
             if (role == null) return '/role-selection';
             if (role == 'farmer') return '/farmer-home';
             if (role == 'buyer') return '/buyer-home';
             if (role == 'transporter') return '/transporter-home';
        }
        
        // If on role selection but role is set
        if (isSelectingRole) {
             final profile = await authRepository.getProfile();
             final role = profile?['role'];
             if (role == 'farmer') return '/farmer-home';
             if (role == 'buyer') return '/buyer-home';
             if (role == 'transporter') return '/transporter-home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(
            body: Center(child: CircularProgressIndicator()), // Transient state
          ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/role-selection',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/farmer-home',
        builder: (context, state) => const FarmerDashboardScreen(),
      ),
      GoRoute(
        path: '/buyer-home',
        builder: (context, state) => const BuyerDashboardScreen(),
      ),
      GoRoute(
        path: '/transporter-home',
        builder: (context, state) => const TransporterDashboardScreen(),
      ),
      GoRoute(
        path: '/add-listing',
        builder: (context, state) => const AddListingScreen(),
      ),
    ],
  );
});

// Helper to convert Stream to Listenable for GoRouter
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final dynamic _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
