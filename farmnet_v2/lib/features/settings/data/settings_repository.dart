import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SettingsRepository {
  final SupabaseClient _supabase;

  SettingsRepository(this._supabase);

  Future<String> getSetting(String key) async {
    try {
      final response = await _supabase
          .from('system_settings')
          .select('value')
          .eq('key', key)
          .single();
      return response['value'] as String;
    } catch (e) {
      // Fallback or rethrow depending on requirement. 
      // Returning empty string or a default message if not found might be safer for UI.
      return '';
    }
  }
}

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(Supabase.instance.client);
});
