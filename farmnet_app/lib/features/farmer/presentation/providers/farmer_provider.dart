import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/farmer_repository.dart';

final farmerOrdersProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final repository = ref.read(farmerRepositoryProvider);
  return await repository.getIncomingOrders();
});
