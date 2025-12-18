import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/storage/storage_service.dart';
import '../../data/auth_repository.dart';

// State class for Auth
class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final String? errorMessage;
  final String? userRole;
  final String? userId;

  AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.errorMessage,
    this.userRole,
    this.userId,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? errorMessage,
    String? userRole,
    String? userId,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      errorMessage: errorMessage,
      userRole: userRole ?? this.userRole,
      userId: userId ?? this.userId,
    );
  }
}

// AuthNotifier Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  return AuthNotifier(authRepository);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final StorageService _storageService = StorageService();

  AuthNotifier(this._authRepository) : super(AuthState());

  // Check initial auth state
  Future<void> checkAuthStatus() async {
    final token = await _storageService.getToken();
    final role = await _storageService.getUserRole();
    final userId = await _storageService.getUserId();

    if (token != null) {
      // Optimistically set state to authenticated while verifying
      state = state.copyWith(isAuthenticated: true, userRole: role, userId: userId);

      try {
        // Verify Token with Backend
        await _authRepository.getUser();
        // If successful, token is valid. No further action needed.
      } catch (e) {
        // If verification fails (especially 401), logout
        if (e.toString().contains('Unauthorized') || e.toString().contains('401')) {
          print('Token validation failed: $e. Logging out...');
          await logout();
        } else {
          // Allow offline access or temporary errors, but log it
          print('Token verification warning: $e');
        }
      }
    }
  }

  // Login
  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final data = await _authRepository.login(email, password);
      
      // Safety Check
      if (data['access_token'] == null) {
        throw Exception('Token not found in response');
      }
      if (data['user'] == null) {
        throw Exception('User data not found in response');
      }

      final token = data['access_token'];
      final user = data['user'];
      final role = user['role'];
      final userId = user['id'].toString();

      await _storageService.saveToken(token);
      await _storageService.saveUserRole(role);
      await _storageService.saveUserId(userId);

      print('Login Success: Role=$role');

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        userRole: role,
        userId: userId,
      );
    } on DioException catch (e) {
      String message = 'Login failed';
      if (e.response != null && e.response!.data != null) {
        message = e.response!.data['message'] ?? message;
      }
      print('AuthProvider DioError: $message');
      state = state.copyWith(isLoading: false, errorMessage: message);
    } catch (e) {
      print('AuthProvider Error: $e');
      // Clean up exception message for UI
      final msg = e.toString().replaceAll('Exception: ', '');
      state = state.copyWith(isLoading: false, errorMessage: msg);
    }
  }

  // Register
  Future<void> register(String name, String email, String password, String role) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final data = await _authRepository.register(name, email, password, role);
      
      // Assuming Register also logs in and returns token
      // Check for access_token here as well
      final token = data['access_token']; 
      final user = data['user'];
      
      if (token != null && user != null) {
         final userRole = user['role'];
         final userId = user['id'].toString();

         await _storageService.saveToken(token);
         await _storageService.saveUserRole(userRole);
         await _storageService.saveUserId(userId);

         state = state.copyWith(
           isLoading: false,
           isAuthenticated: true,
           userRole: userRole,
           userId: userId,
         );
      } else {
        // If register API doesn't return token, maybe require login
        // But for this flow, let's assume it should return it or just stop loading
        state = state.copyWith(isLoading: false); 
        // Note: The UI usually navigates on success or shows a message.
        // If we want auto-login, we need the token.
      }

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
  Future<void> logout() async {
    await _storageService.clearSession();
    state = AuthState(isAuthenticated: false);
  }
}
