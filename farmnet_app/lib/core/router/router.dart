import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/farmer/presentation/screens/farmer_dashboard.dart';
import '../../features/farmer/presentation/screens/add_listing_screen.dart';
import '../../features/farmer/presentation/screens/add_listing_screen.dart';
import '../../features/farmer/presentation/screens/listing_detail_screen.dart'; // අලුත් Import එක
import '../../features/buyer/presentation/screens/buyer_dashboard.dart';
import '../../features/transporter/presentation/screens/transporter_dashboard.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: AuthNotifierListenable(ref.read(authProvider.notifier)),
    redirect: (context, state) {
      final isLoggingIn = state.uri.toString() == '/login';
      final isRegistering = state.uri.toString() == '/register';
      final isAuthenticated = authState.isAuthenticated;
      final userRole = authState.userRole;

      // If not authenticated and not on login/register pages, redirect to login
      if (!isAuthenticated) {
        if (isLoggingIn || isRegistering) return null;
        return '/login';
      }

      // If authenticated and on login/register pages, redirect to role-specific home
      if (isAuthenticated && (isLoggingIn || isRegistering)) {
        if (userRole == 'farmer') return '/farmer-home';
        if (userRole == 'buyer') return '/buyer-home';
        if (userRole == 'transporter') return '/transporter-home';
        return '/login'; // Fallback
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/farmer-home',
        builder: (context, state) => const FarmerDashboard(),
      ),
      // New route for adding listings
      GoRoute(
        path: '/add-listing',
        builder: (context, state) => const AddListingScreen(),
      ),
      GoRoute(
        path: '/listing-detail',
        builder: (context, state) {
          final listing = state.extra as Map<String, dynamic>;
          return ListingDetailScreen(listing: listing);
        },
      ),

      GoRoute(
        path: '/buyer-home',
        builder: (context, state) => const BuyerDashboard(),
      ),
      GoRoute(
        path: '/transporter-home',
        builder: (context, state) => const TransporterDashboard(),
      ),
    ],
  );
});

// Helper to make AuthNotifier listenable for GoRouter
class AuthNotifierListenable extends ChangeNotifier {
  final AuthNotifier _notifier;

  AuthNotifierListenable(this._notifier) {
    _notifier.addListener((state) {
      notifyListeners();
    });
  }
}