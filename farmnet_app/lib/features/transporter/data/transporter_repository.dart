import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';

final transporterRepositoryProvider = Provider<TransporterRepository>((ref) {
  return TransporterRepository();
});

class TransporterRepository {
  final DioClient _dioClient = DioClient();

  // Get Available Jobs (Ready for Pickup)
  Future<List<dynamic>> getAvailableJobs() async {
    try {
      // Endpoint to fetch orders with status='ready_for_pickup'
      final response = await _dioClient.get('/transporter/jobs');
      if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  // Get My Deliveries (Accepted Jobs)
  Future<List<dynamic>> getMyDeliveries() async {
    try {
      final response = await _dioClient.get('/transporter/my-jobs');
      if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  // Update Job Status
  Future<void> updateJobStatus(int orderId, String status) async {
    try {
      await _dioClient.put(
        '/orders/$orderId/status',
        data: {'status': status},
      );
    } catch (e) {
      rethrow;
    }
  }

  // Accept Job (Legacy wrapper)
  Future<void> acceptJob(int orderId) async {
    await updateJobStatus(orderId, 'driver_assigned');
  }

  // Get Transporter Stats (Earnings)
  Future<Map<String, dynamic>> getTransporterStats() async {
    try {
      final response = await _dioClient.get('/transporter/stats');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
