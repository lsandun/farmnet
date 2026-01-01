import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MarketplaceRepository {
  final SupabaseClient _supabase;

  MarketplaceRepository(this._supabase);

  Future<List<Map<String, dynamic>>> getProductTypes() async {
    final response = await _supabase
        .from('product_types')
        .select()
        .order('name', ascending: true);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> addListing({
    required String title,
    required String description,
    required double pricePerKg,
    required double availableQty,
    required double minOrderQty,
    required String category,
    required List<XFile> images,
    required DateTime expiryDate,
    required DateTime harvestDate,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    List<String> imageUrls = [];

    // 1. පින්තූර Upload කිරීම
    for (var image in images) {
      final bytes = await image.readAsBytes();
      final fileExt = image.path.split('.').last;
      final fileName = '${user.id}/${DateTime.now().millisecondsSinceEpoch}_${images.indexOf(image)}.$fileExt';
      
      await _supabase.storage.from('listing_images').uploadBinary(
        fileName,
        bytes,
        fileOptions: const FileOptions(contentType: 'image/jpeg'),
      );

      final imageUrl = _supabase.storage.from('listing_images').getPublicUrl(fileName);
      imageUrls.add(imageUrl);
    }

    // 2. දත්ත ඇතුලත් කිරීම (Column Names 100% ක් නිවැරදි කර ඇත)
    await _supabase.from('listings').insert({
      'farmer_id': user.id,
      'title': title,
      'description': description,
      'price_per_kg': pricePerKg,          // ✅ නිවැරදි නම
      'available_qty_kg': availableQty,    // ✅ නිවැරදි නම
      'min_order_qty_kg': minOrderQty,     // ✅ නිවැරදි නම
      'category': category,
      'image_urls': imageUrls,
      'harvest_date': harvestDate.toIso8601String(),
      'expiry_date': expiryDate.toIso8601String(),
    });
  }

  // 4. Get All Listings (Buyer) with Search
  Future<List<Map<String, dynamic>>> getAllListings({String? category, String? searchQuery}) async {
    var query = _supabase.from('listings').select();

    if (category != null && category != 'All') {
      query = query.eq('category', category);
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('title', '%$searchQuery%');
    }
    
    final response = await query.order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<Map<String, dynamic>>> getMyListings() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('listings')
        .select()
        .eq('farmer_id', user.id)
        .order('created_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }

  Future<int> placeOrder({
    required int listingId,
    required double quantityKg,
    required int addressId,
    required String paymentMethod,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final orderId = await _supabase.rpc('place_order', params: {
      'p_listing_id': listingId,
      'p_qty': quantityKg,
      'p_address_id': addressId,
      'p_payment_method': paymentMethod,
    });
    
    return orderId as int;
  }

  Future<Map<String, dynamic>> getListing(int id) async {
    final response = await _supabase
        .from('listings')
        .select()
        .eq('id', id)
        .single();
    return response;
  }

  // 6. Get Incoming Orders (For Farmer)
  Future<List<Map<String, dynamic>>> getIncomingOrders() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('orders')
        .select('*, profiles:buyer_id(*), listings:listing_id(*), user_addresses:delivery_address_id(*)')
        .eq('farmer_id', user.id)
        .order('created_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }

  // 7. Update Order Status
  Future<void> updateOrderStatus(int orderId, String newStatus) async {
    await _supabase
        .from('orders')
        .update({'status': newStatus})
        .eq('id', orderId);
  }

  // 8. Get Farmer Stats
  Future<Map<String, dynamic>> getFarmerStats() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return {'totalSales': 0.0, 'pendingCount': 0, 'activeCount': 0};

    final response = await _supabase
        .from('orders')
        .select('status, total_price')
        .eq('farmer_id', user.id);

    double totalSales = 0.0;
    int pendingCount = 0;
    int activeCount = 0;

    for (var order in response) {
      final status = order['status'] as String?;
      final price = (order['total_price'] as num?)?.toDouble() ?? 0.0;

      if (status == 'completed' || status == 'delivered') {
        totalSales += price;
      } else if (status == 'pending') {
        pendingCount++;
      } else if (status == 'accepted' || status == 'in_transit' || status == 'ready_for_pickup') {
        activeCount++;
      }
    }

    return {
      'totalSales': totalSales,
      'pendingCount': pendingCount,
      'activeCount': activeCount,
    };
  }

  // 9. Get Buyer Orders (My Orders)
  Future<List<Map<String, dynamic>>> getMyOrders() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('orders')
        .select('*, listings(*), profiles:farmer_id(*), user_addresses:delivery_address_id(*)')
        .eq('buyer_id', user.id)
        .order('created_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }
}

final marketplaceRepositoryProvider = Provider<MarketplaceRepository>((ref) {
  return MarketplaceRepository(Supabase.instance.client);
});