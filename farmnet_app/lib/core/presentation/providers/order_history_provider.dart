import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../constants/app_urls.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../core/storage/storage_service.dart';

final orderHistoryProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final dio = Dio(BaseOptions(
    baseUrl: AppUrls.baseUrl,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  final authState = ref.watch(authProvider);
  final role = authState.userRole;

  final storage = StorageService();
  final token = await storage.getToken();

  if (token == null) return [];

  dio.options.headers['Authorization'] = 'Bearer $token';

  try {
    String endpoint = '';
    
    if (role == 'farmer') {
      // For farmer, we use the orders endpoint but might filter locally for "Completed" if desired.
      // But typically History = All Past Orders.
      // Let's use the standard endpoint and maybe filter in UI.
      endpoint = '/farmer/orders'; 
    } else if (role == 'buyer') {
      endpoint = '/buyer/orders';
    } else if (role == 'transporter') {
      endpoint = '/transporter/history';
    } else {
      return [];
    }

    final response = await dio.get(endpoint);
    
    if (response.statusCode == 200) {
      final List<dynamic> data = response.data is List ? response.data : response.data['data'] ?? [];
      // Optional: Filter for "Completed" / "Delivered" / "Cancelled" if strictly "History".
      // Usually "History" implies everything that is NOT active. 
      // But user might want to see EVERYTHING.
      return data;
    }
    return [];
  } catch (e) {
    throw Exception('Failed to load order history: $e');
  }
});
