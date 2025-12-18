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

  // Accept Job (Update status to driver_assigned)
  Future<void> acceptJob(int orderId) async {
    try {
      await _dioClient.put(
        '/orders/$orderId/status',
        data: {'status': 'driver_assigned'}, // Or 'driver_accepted'
      );
    } catch (e) {
      rethrow;
    }
  }
}
