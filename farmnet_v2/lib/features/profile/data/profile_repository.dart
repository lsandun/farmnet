import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRepository {
  final SupabaseClient _supabase;

  ProfileRepository(this._supabase);

  // 1. Get Profile Data
  Future<Map<String, dynamic>?> getProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      return data;
    } catch (e) {
      return null;
    }
  }

  // 2. Update Profile & Upload Avatar
  Future<void> updateProfile({
    File? imageFile,
    String? fullName,
    String? phone,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    String? avatarUrl;

    // Upload Image if provided
    if (imageFile != null) {
      final fileExt = imageFile.path.split('.').last;
      final fileName = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      
      await _supabase.storage.from('avatars').upload(
        fileName,
        imageFile,
        fileOptions: const FileOptions(upsert: true),
      );
      
      avatarUrl = _supabase.storage.from('avatars').getPublicUrl(fileName);
    }

    // Prep Update Data
    final updates = {
      'id': user.id,
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    if (fullName != null) updates['full_name'] = fullName;
    if (phone != null) updates['phone_number'] = phone;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    
    // Upsert Profile
    await _supabase.from('profiles').upsert(updates);
  }

  // 3. Get Addresses (Filtered by soft delete)
  Future<List<Map<String, dynamic>>> getAddresses() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final response = await _supabase
        .from('user_addresses')
        .select()
        .eq('user_id', user.id)
        .filter('deleted_at', 'is', null) // Filter out deleted addresses
        .order('created_at', ascending: false);
    
    return List<Map<String, dynamic>>.from(response);
  }

  // 4. Add New Address
  Future<void> addAddress({
    required String label,
    required String addressLine,
    required String city,
    String? district,
    String? contactNumber,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _supabase.from('user_addresses').insert({
      'user_id': user.id,
      'label': label,
      'address_line': addressLine,
      'city': city,
      'district': district,
      'contact_number': contactNumber,
    });
  }

  // 5. Delete Address (Soft Delete)
  Future<void> deleteAddress(int id) async {
    await _supabase.from('user_addresses').update({
      'deleted_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  // --- Transporter Vehicle Management ---

  // 6. Get Vehicle Types
  Future<List<Map<String, dynamic>>> getVehicleTypes() async {
    final response = await _supabase.from('vehicle_types').select().order('base_fee');
    return List<Map<String, dynamic>>.from(response);
  }

  // 7. Get Current Transporter Vehicle
  Future<int?> getTransporterVehicleId() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;
    
    try {
      final response = await _supabase
          .from('transporters')
          .select('vehicle_type_id')
          .eq('id', user.id)
          .maybeSingle();
          
      return response?['vehicle_type_id'] as int?;
    } catch (e) {
      return null;
    }
  }

  // 8. Update Transporter Vehicle
  Future<void> updateTransporterVehicle(int vehicleTypeId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _supabase.from('transporters').upsert({
      'id': user.id,
      'vehicle_type_id': vehicleTypeId,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
  // --- Farmer Details Management ---

  // 9. Get Farmer Details
  Future<Map<String, dynamic>?> getFarmerDetails() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    try {
      final response = await _supabase
          .from('farmers')
          .select()
          .eq('id', user.id)
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  // 10. Update Farmer Details
  Future<void> updateFarmerDetails({
    required String farmName,
    String? aboutFarm,
    required String mainCrops,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _supabase.from('farmers').upsert({
      'id': user.id,
      'farm_name': farmName,
      'about_farm': aboutFarm,
      'main_crops': mainCrops,
    });
  }
}

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(Supabase.instance.client);
});
