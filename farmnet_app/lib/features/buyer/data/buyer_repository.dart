import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';

final buyerRepositoryProvider = Provider<BuyerRepository>((ref) {
  return BuyerRepository();
});

class BuyerRepository {
  final DioClient _dioClient = DioClient();

  // Get All Marketplace Listings
  // Assuming /listings returns all listings if no filter is applied
  Future<List<dynamic>> getMarketplaceListings() async {
    try {
      final response = await _dioClient.get('/listings');
      // Similar parsing logic as Farmer
      if (response.data is Map && response.data.containsKey('data')) {
        return response.data['data'];
      } else if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
  // Place Order
  Future<void> placeOrder({
    required int listingId,
    required double quantity,
    required double price,
    required String deliveryAddress,
    required String deliveryDistrict,
  }) async {
    try {
      await _dioClient.post(
        '/orders', // Endpoint for creating an order
        data: {
          'listing_id': listingId,
          'quantity': quantity,
          'offered_price': price,
          'delivery_address': deliveryAddress,
          'delivery_district': deliveryDistrict,
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}
