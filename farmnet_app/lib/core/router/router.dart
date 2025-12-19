import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/farmer/presentation/screens/farmer_dashboard.dart';
import '../../features/farmer/presentation/screens/add_listing_screen.dart';
import '../../features/farmer/presentation/screens/listing_detail_screen.dart'; 
import '../../features/farmer/presentation/screens/my_reviews_screen.dart';
import '../../features/farmer/presentation/screens/farmer_order_detail_screen.dart';
import '../../features/buyer/presentation/screens/buyer_dashboard.dart';
import '../../features/buyer/presentation/screens/farmer_profile_screen.dart';
import '../../features/transporter/presentation/screens/transporter_dashboard.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/edit_profile_screen.dart';
import '../presentation/screens/contact_support_screen.dart';
import '../presentation/screens/settings_screen.dart';
import '../presentation/screens/order_history_screen.dart';
import '../presentation/screens/order_details_screen.dart';

final goRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: AuthNotifierListenable(ref.read(authProvider.notifier)),
    redirect: (context, state) {
      final isLoggingIn = state.uri.toString() == '/login';
      final isRegistering = state.uri.toString() == '/register';
      final isOnboarding = state.uri.toString() == '/onboarding';
      final isAuthenticated = authState.isAuthenticated;
      final userRole = authState.userRole;

      // If not authenticated and not on public pages, redirect to onboarding
      if (!isAuthenticated) {
        if (isLoggingIn || isRegistering || isOnboarding) return null;
        return '/onboarding';
      }

      // If authenticated and on public pages, redirect to role-specific home
      if (isAuthenticated && (isLoggingIn || isRegistering || isOnboarding)) {
        if (userRole == 'farmer') return '/farmer-home';
        if (userRole == 'buyer') return '/buyer-home';
        if (userRole == 'transporter') return '/transporter-home';
        return '/login'; // Fallback
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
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
        path: '/farmer-order-detail',
        builder: (context, state) => FarmerOrderDetailScreen(order: state.extra as Map<String, dynamic>),
      ),
      // New route for farmer reviews
      GoRoute(
        path: '/farmer-reviews',
        builder: (context, state) => const MyReviewsScreen(),
      ),
      GoRoute(
        path: '/buyer-home',
        builder: (context, state) => const BuyerDashboard(),
      ),
      GoRoute(
        path: '/transporter-home',
        builder: (context, state) => const TransporterDashboard(),
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const ContactSupportScreen(),
      ),
      GoRoute(
        path: '/order-history',
        builder: (context, state) {
          final filter = state.uri.queryParameters['filter'];
          return OrderHistoryScreen(filter: filter);
        },
      ),
      GoRoute(
        path: '/order-details',
        builder: (context, state) {
          final order = state.extra as Map<String, dynamic>;
          return OrderDetailsScreen(order: order);
        },
      ),
      GoRoute(
        path: '/farmer-profile',
        builder: (context, state) {
          final extras = state.extra as Map<String, dynamic>;
          return FarmerProfileScreen(
            farmerId: extras['id'],
            farmerName: extras['name'],
            profileImage: extras['image'],
          );
        },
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