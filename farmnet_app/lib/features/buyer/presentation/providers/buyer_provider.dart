import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/buyer_repository.dart';

// State Class
class BuyerState {
  final bool isLoading;
  final List<dynamic> listings;
  final String? error;

  BuyerState({
    this.isLoading = false,
    this.listings = const [],
    this.error,
  });

  BuyerState copyWith({
    bool? isLoading,
    List<dynamic>? listings,
    String? error,
  }) {
    return BuyerState(
      isLoading: isLoading ?? this.isLoading,
      listings: listings ?? this.listings,
      error: error ?? this.error,
    );
  }
}

// Notifier
class BuyerNotifier extends StateNotifier<BuyerState> {
  final BuyerRepository _repository;

  BuyerNotifier(this._repository) : super(BuyerState());

  Future<void> loadMarketplaceListings() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final listings = await _repository.getMarketplaceListings();
      state = state.copyWith(isLoading: false, listings: listings);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
  Future<bool> placeOrder({
    required int listingId,
    required double quantity,
    required double price,
    required String deliveryAddress,
    required String deliveryDistrict,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.placeOrder(
        listingId: listingId,
        quantity: quantity,
        price: price,
        deliveryAddress: deliveryAddress,
        deliveryDistrict: deliveryDistrict,
      );
      // Optionally refresh listings if needed
      await loadMarketplaceListings(); 
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

// Provider
final buyerProvider = StateNotifierProvider<BuyerNotifier, BuyerState>((ref) {
  final repository = ref.watch(buyerRepositoryProvider);
  return BuyerNotifier(repository);
});
