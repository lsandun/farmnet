import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/storage/storage_service.dart';
import '../../data/auth_repository.dart';

class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final String? profileImage; // Added profileImage
  final Map<String, dynamic>? farmerDetails;
  final Map<String, dynamic>? buyerDetails;
  final Map<String, dynamic>? transporterDetails;

  User({
    required this.id, 
    required this.name, 
    required this.email, 
    this.phone,
    required this.role,
    this.profileImage, // Added to constructor
    this.farmerDetails,
    this.buyerDetails,
    this.transporterDetails,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      role: json['role'],
      profileImage: json['profile_image'], // Added mapping
      farmerDetails: json['farmer_profile'],
      buyerDetails: json['buyer_profile'],
      transporterDetails: json['transporter_profile'],
    );
  }
}

// State class for Auth
class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;
  final User? user; // Added User object

  // Helper getters for compatibility
  String? get userRole => user?.role;
  String? get userId => user?.id;

  AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
    this.user,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    User? user,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      errorMessage: errorMessage,
      user: user ?? this.user,
    );
  }
}

// AuthNotifier Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  final storage = StorageService();
  return AuthNotifier(repository, storage);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  final StorageService _storage;

  AuthNotifier(this._repository, this._storage) : super(AuthState());

  // Check Auth Status (On App Start)
  Future<void> checkAuthStatus() async {
    final token = await _storage.getToken();
    if (token != null) {
      // Token exists, verify it
      try {
        final userData = await _repository.getUser(); // API call to /user
        final user = User.fromJson(userData);
        state = AuthState(isAuthenticated: true, user: user);
      } catch (e) {
        // If 401, token is invalid
        await logout();
      }
    } else {
      state = AuthState(isAuthenticated: false);
    }
  }

  // Login
  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _repository.login(email, password);
      
      // Save Token
      final token = response['access_token']; // Changed key
      if (token == null) {
          throw Exception('Token not found in response');
      }
      await _storage.saveToken(token);
      
      // Get User Details
      User? user;
      if (response['user'] != null) {
        user = User.fromJson(response['user']);
      } else {
         final userData = await _repository.getUser();
         user = User.fromJson(userData);
      }
      
      state = AuthState(isAuthenticated: true, user: user);
    } on DioException catch (e) {
      String message = 'Login failed';
      if (e.response != null && e.response!.data != null) {
        message = e.response!.data['message'] ?? message;
      }
      print('AuthProvider DioError: $message');
      state = state.copyWith(isLoading: false, errorMessage: message);
    } catch (e) {
      print('AuthProvider Error: $e');
      final msg = e.toString().replaceAll('Exception: ', '');
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  // Register
  Future<void> register(String name, String email, String password, String role) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final response = await _repository.register(name, email, password, role);
      
      // Auto login or ask to login
      final token = response['access_token']; // Changed key
      if (token != null) {
          await _storage.saveToken(token);
      }
      
       User? user;
      if (response['user'] != null) {
        user = User.fromJson(response['user']);
      } else {
         // If partial response, try fetch
         try {
            final userData = await _repository.getUser();
            user = User.fromJson(userData);
         } catch(e) { /* ignore if token invalid */ }
      }

      state = AuthState(isAuthenticated: token != null, user: user);
    } on DioException catch (e) {
      String message = 'Registration failed';
      if (e.response != null && e.response!.data != null) {
         message = e.response!.data['message'] ?? message;
      }
      state = state.copyWith(isLoading: false, errorMessage: message);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // Logout
  Future<void> updateProfile(Map<String, dynamic> data, {dynamic imageFile}) async { // Added imageFile param
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final response = await _repository.updateProfile(data, imageFile: imageFile);
      // Assuming response['user'] contains the updated user object
      final updatedUser = User.fromJson(response['user']);
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        user: updatedUser,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    await _storage.clearSession();
    state = AuthState(isAuthenticated: false);
  }
}
