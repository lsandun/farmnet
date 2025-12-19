import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_urls.dart';
import '../../../core/network/dio_client.dart';

// Provider for AuthRepository
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

class AuthRepository {
  final DioClient _dioClient = DioClient();

  // Login
  Future<Map<String, dynamic>> login(String email, String password) async {
    print('Attempting login for: $email');
    try {
      final response = await _dioClient.post(
        AppUrls.login,
        data: {
          'email': email,
          'password': password,
        },
      );
      print('Login Response Status: ${response.statusCode}');
      print('Login Response Data: ${response.data}');
      return response.data;
    } on DioException catch (e) {
      print('Login DioError: ${e.message}');
      print('Login Response: ${e.response?.data}');
      
      if (e.response?.statusCode == 422) {
        throw Exception(e.response?.data['message'] ?? 'Validation failed');
      } else if (e.response?.statusCode == 401) {
        throw Exception('Invalid Credentials');
      } else {
        throw Exception('Connection Error: ${e.response?.statusCode}');
      }
    } catch (e) {
      print('Login General Error: $e');
      throw Exception('Connection Error: $e');
    }
  }

  // Register
  Future<Map<String, dynamic>> register(String name, String email, String password, String role) async {
    try {
      final response = await _dioClient.post(
        AppUrls.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': role,
          'password_confirmation': password, // Assuming API requires this
        },
      );
      return response.data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 422) {
        throw Exception(e.response?.data['message'] ?? 'Validation failed');
      } else if (e.response?.statusCode == 401) {
        throw Exception('Invalid Credentials');
      } else {
        throw Exception('Connection Error');
      }
    } catch (e) {
      throw Exception('Connection Error');
    }
  }
  // Get User (Verify Token)
  Future<Map<String, dynamic>> getUser() async {
    try {
      final response = await _dioClient.get('/user');
      return response.data; // Should return user object
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized');
      }
      rethrow;
    }
  }
  // Update Profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data, {dynamic imageFile}) async {
    try {
      if (imageFile != null) {
        // Image Upload Path (Multipart)
        FormData formData = FormData.fromMap(data);
        String fileName = imageFile.path.split('/').last;
        formData.files.add(MapEntry(
            'image',
            await MultipartFile.fromFile(imageFile.path, filename: fileName),
        ));

        // Use POST with method spoofing for Laravel Multipart PUT support
        final response = await _dioClient.post(
          '/profile?_method=PUT', 
          data: formData,
        );
        return response.data;
      } else {
        // Text-Only Path (JSON)
        final response = await _dioClient.put(
          '/profile',
          data: data,
        );
        return response.data;
      }
    } on DioException catch (e) {
      throw Exception('Update profile failed: ${e.message}');
    }
  }
}
