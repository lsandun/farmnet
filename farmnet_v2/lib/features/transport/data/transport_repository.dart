import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransportRepository {
  final SupabaseClient _supabase;

  TransportRepository(this._supabase);

  // 1. Get Available Jobs (Accepted orders with no transporter)
  // Optional: Filter by list of districts
  Future<List<Map<String, dynamic>>> getAvailableJobs({List<String>? filterDistricts}) async {
    var query = _supabase
        .from('orders')
        .select('*, profiles:buyer_id(*), listings:listing_id(*), user_addresses:delivery_address_id(*)')
        .eq('status', 'accepted')
        .filter('transporter_id', 'is', null)
        .order('created_at', ascending: false);
    
    // Note: Filtering by JSON/Joined columns in Supabase (Postgrest) can be tricky.
    // Ideally, we filter by a direct column. Since 'district' is in the joined 'user_addresses' or 'listing -> farmer',
    // doing a "where x in y" on joined tables is complex with basic client SDK.
    // STRATEGY: Fetch all open jobs (usually not huge) and filter in Dart, OR use an RPC.
    // For now, let's filter in Dart for simplicity if filters are provided.
    
    final response = await query;
    final List<Map<String, dynamic>> jobs = List<Map<String, dynamic>>.from(response);

    if (filterDistricts != null && filterDistricts.isNotEmpty) {
      return jobs.where((job) {
        final address = job['user_addresses'] ?? {};
        final district = address['district'] as String?;
        return district != null && filterDistricts.contains(district);
      }).toList();
    }
    
    return jobs;
  }

  // --- Transporter Profile ---

  Future<Map<String, dynamic>?> getTransporterProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await _supabase
          .from('transporters')
          .select()
          .eq('id', user.id)
          .single();
      return response;
    } catch (e) {
      return null; // Profile might not exist yet
    }
  }

  Future<void> updateTransporterProfile({
    List<String>? preferredDistricts,
    String? vehicleType,
    String? vehicleNumber,
    double? maxCapacity,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final updates = <String, dynamic>{
      'id': user.id, // For upsert
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (preferredDistricts != null) updates['preferred_districts'] = preferredDistricts;
    if (vehicleType != null) updates['vehicle_type'] = vehicleType;
    if (vehicleNumber != null) updates['vehicle_number'] = vehicleNumber;
    if (maxCapacity != null) updates['max_capacity_kg'] = maxCapacity;

    await _supabase.from('transporters').upsert(updates);
  }

  // 2. Get My Deliveries (Orders accepted by this transporter)
  Future<List<Map<String, dynamic>>> getMyDeliveries() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('orders')
        .select('*, profiles:buyer_id(*), listings:listing_id(*), user_addresses:delivery_address_id(*)')
        .eq('transporter_id', user.id)
        .neq('delivery_status', 'delivered') // Show active deliveries
        .order('created_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }

  // 3. Accept Job
  Future<void> acceptJob(int orderId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _supabase
        .from('orders')
        .update({
          'transporter_id': user.id,
          'delivery_status': 'in_transit'
        })
        .eq('id', orderId);
  }

  // 4. Mark as Delivered
  Future<void> markAsDelivered(int orderId) async {
    await _supabase
        .from('orders')
        .update({
          'delivery_status': 'delivered',
          'status': 'completed'
        })
        .eq('id', orderId);
  }
}

final transportRepositoryProvider = Provider<TransportRepository>((ref) {
  return TransportRepository(Supabase.instance.client);
});
