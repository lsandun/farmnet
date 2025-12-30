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

  // --- Vehicle & Stats ---

  // Fetch all vehicle types (for dropdowns)
  Future<List<Map<String, dynamic>>> getVehicleTypes() async {
    final response = await _supabase.from('vehicle_types').select().order('base_fee');
    return List<Map<String, dynamic>>.from(response);
  }

  // Get Transporter Load Stats
  // Returns: {currentLoad: double, maxCapacity: double, vehicleName: String, vehicleType: Map}
  Future<Map<String, dynamic>> getTransporterStats() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return {'currentLoad': 0.0, 'maxCapacity': 0.0, 'vehicleName': 'None'};

    // 1. Get Profile with Vehicle Type
    final profile = await _supabase
        .from('transporters')
        .select('*, vehicle_types(*)')
        .eq('id', user.id)
        .maybeSingle();

    if (profile == null) return {'currentLoad': 0.0, 'maxCapacity': 0.0, 'vehicleName': 'None'};

    final vehicle = profile['vehicle_types'] ?? {};
    final maxCap = (vehicle['max_capacity_kg'] as num?)?.toDouble() ?? 0.0;
    final vName = vehicle['name'] ?? 'Unknown';

    // 2. Calculate Current Load (Sum of active deliveries)
    final activeJobs = await _supabase
        .from('orders')
        .select('quantity_kg')
        .eq('transporter_id', user.id)
        .neq('delivery_status', 'delivered'); // Only active jobs

    double currentLoad = 0.0;
    for (var job in activeJobs) {
      currentLoad += (job['quantity_kg'] as num?)?.toDouble() ?? 0.0;
    }

    return {
      'currentLoad': currentLoad,
      'maxCapacity': maxCap,
      'vehicleName': vName,
      'vehicleType': vehicle, // Store full object for fee calc
    };
  }

  // Calculate Fee
  double calculateFee(double weightKg, Map<String, dynamic> vehicleType) {
    final base = (vehicleType['base_fee'] as num?)?.toDouble() ?? 0.0;
    final perKg = (vehicleType['price_per_kg'] as num?)?.toDouble() ?? 0.0;
    return base + (weightKg * perKg);
  }

  // 3. Accept Job (Updated with Fee)
  Future<void> acceptJob(int orderId, double fee) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _supabase
        .from('orders')
        .update({
          'transporter_id': user.id,
          'delivery_status': 'in_transit',
          'transport_fee': fee,
        })
        .eq('id', orderId);
  }

  // 4. Complete Job (Mark as Delivered)
  Future<void> completeJob(int orderId) async {
    await _supabase
        .from('orders')
        .update({
          'delivery_status': 'delivered',
          'status': 'completed',
          'updated_at': DateTime.now().toIso8601String(), 
        })
        .eq('id', orderId);
  }

  // --- Profile Updates (Existing) ---
  Future<Map<String, dynamic>?> getTransporterProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    return await _supabase.from('transporters').select('*, vehicle_types(*)').eq('id', user.id).maybeSingle();
  }

  Future<void> updateTransporterProfile({
    List<String>? preferredDistricts,
    int? vehicleTypeId,
    String? vehicleNumber,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final updates = <String, dynamic>{
      'id': user.id,
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (preferredDistricts != null) updates['preferred_districts'] = preferredDistricts;
    if (vehicleTypeId != null) updates['vehicle_type_id'] = vehicleTypeId;
    if (vehicleNumber != null) updates['vehicle_number'] = vehicleNumber;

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

  // 5. Get Dashboard Stats (Earnings, Completed, Active)
  Future<Map<String, dynamic>> getDashboardStats() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return {'earnings': 0.0, 'completed': 0, 'active': 0};

    // Completed Jobs & Earnings
    final completedResponse = await _supabase
        .from('orders')
        .select('transport_fee')
        .eq('transporter_id', user.id)
        .eq('delivery_status', 'delivered');
        
    double earnings = 0.0;
    int completedCount = completedResponse.length;
    
    for (var job in completedResponse) {
      earnings += (job['transport_fee'] as num?)?.toDouble() ?? 0.0;
    }

    // Active Jobs Count
    final activeResponse = await _supabase
        .from('orders')
        .select('id') // just select id to count
        .eq('transporter_id', user.id)
        .neq('delivery_status', 'delivered');
        
    int activeCount = activeResponse.length;

    return {
      'earnings': earnings,
      'completed': completedCount,
      'active': activeCount,
    };
  }
}

final transportRepositoryProvider = Provider<TransportRepository>((ref) {
  return TransportRepository(Supabase.instance.client);
});
