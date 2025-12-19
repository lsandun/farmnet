import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';

final farmerRepositoryProvider = Provider<FarmerRepository>((ref) {
  return FarmerRepository();
});

class FarmerRepository {
  final DioClient _dioClient = DioClient();

  // Create Listing
  Future<Response> createListing({
    required String title,
    required String description,
    required double quantity,
    required double price,
    double minOrderQty = 1.0, // Default 1.0 if not specified
    required int categoryId,
    required String unit,
    required String currency,
    required String pickupLocation,
    required String pickupDistrict,
    required String harvestDate,
    required String expiryDate,
    File? image, // Optional image
  }) async {
    try {
      FormData formData = FormData.fromMap({
        'title': title,
        'description': description,
        'quantity': quantity,
        'min_order_qty': minOrderQty,
        'price_per_unit': price, // Mapping price to price_per_unit
        'category_id': categoryId,
        'unit': unit,
        'currency': currency,
        'pickup_location_address': pickupLocation,
        'pickup_district': pickupDistrict,
        'harvest_date': harvestDate,
        'expiry_date': expiryDate,
      });

      if (image != null) {
        String fileName = image.path.split('/').last;
        // The backend expects images as an array 'images[]'
        formData.files.add(MapEntry(
          'images[]',
          await MultipartFile.fromFile(image.path, filename: fileName),
        ));
      }

      final response = await _dioClient.post(
        '/listings', // Assuming endpoint is roughly /listings or relative to base
        data: formData,
      );

      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Get My Listings
  Future<List<dynamic>> getMyListings({String? userId}) async {
    try {
      final endpoint = userId != null ? '/listings?farmer_id=$userId' : '/listings';
      final response = await _dioClient.get(endpoint);
      print('My Listings Response: ${response.data}'); // Debug Log
      
      if (response.data is Map && response.data.containsKey('data')) {
        return response.data['data'];
      } else if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      print('Get Listings Error: $e');
      rethrow;
    }
  }

  // Delete Listing
  Future<void> deleteListing(int id) async {
    try {
      await _dioClient.delete('/listings/$id');
    } catch (e) {
      rethrow;
    }
  }

  // Get Incoming Orders
  Future<List<dynamic>> getIncomingOrders() async {
    try {
      final response = await _dioClient.get('/farmer/orders');
      if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  // Update Order Status
  Future<void> updateOrderStatus(int orderId, String status) async {
    try {
      await _dioClient.put(
        '/orders/$orderId/status',
        data: {'status': status},
      );
    } catch (e) {
      rethrow;
    }
  }
}
