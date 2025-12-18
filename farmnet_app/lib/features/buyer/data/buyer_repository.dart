import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';

final buyerRepositoryProvider = Provider<BuyerRepository>((ref) {
  return BuyerRepository();
});

class BuyerRepository {
  final DioClient _dioClient = DioClient();

  // Get All Marketplace Listings
  Future<List<dynamic>> getMarketplaceListings({
    String? searchQuery,
    String? district,
    double? minPrice,
    double? maxPrice,
    double? minQty,
    String? sortBy,
  }) async {
    try {
      final Map<String, dynamic> queryParams = {};
      if (searchQuery != null && searchQuery.isNotEmpty) queryParams['search'] = searchQuery;
      if (district != null && district.isNotEmpty) queryParams['district'] = district;
      if (minPrice != null) queryParams['min_price'] = minPrice;
      if (maxPrice != null) queryParams['max_price'] = maxPrice;
      if (minQty != null) queryParams['min_qty'] = minQty;
      if (sortBy != null && sortBy.isNotEmpty) queryParams['sort_by'] = sortBy;

      final response = await _dioClient.get(
        '/listings',
        queryParameters: queryParams,
      );
      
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
  // Get My Orders
  Future<List<dynamic>> getMyOrders() async {
    try {
      final response = await _dioClient.get('/buyer/orders');
      if (response.data is List) {
        return response.data;
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}
