import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile_repository.dart';

final profileProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  // Use .watch to access the repository provider, but call the method inside.
  return ref.watch(profileRepositoryProvider).getProfile();
});
