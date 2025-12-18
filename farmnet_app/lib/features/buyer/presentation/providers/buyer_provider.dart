import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/buyer_repository.dart';

// State Class
class BuyerState {
  final bool isLoading;
  final List<dynamic> listings;
  final List<dynamic> orders; // Added orders
  final String? error;

  BuyerState({
    this.isLoading = false,
    this.listings = const [],
    this.orders = const [],
    this.error,
  });

  BuyerState copyWith({
    bool? isLoading,
    List<dynamic>? listings,
    List<dynamic>? orders,
    String? error,
  }) {
    return BuyerState(
      isLoading: isLoading ?? this.isLoading,
      listings: listings ?? this.listings,
      orders: orders ?? this.orders,
      error: error ?? this.error,
    );
  }
}

// Notifier
class BuyerNotifier extends StateNotifier<BuyerState> {
  final BuyerRepository _repository;

  BuyerNotifier(this._repository) : super(BuyerState());

  Future<void> loadMarketplaceListings({
    String? searchQuery,
    String? district,
    double? minPrice,
    double? maxPrice,
    double? minQty,
    String? sortBy,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final listings = await _repository.getMarketplaceListings(
        searchQuery: searchQuery,
        district: district,
        minPrice: minPrice,
        maxPrice: maxPrice,
        minQty: minQty,
        sortBy: sortBy,
      );
      state = state.copyWith(isLoading: false, listings: listings);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> loadMyOrders() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final orders = await _repository.getMyOrders();
      state = state.copyWith(isLoading: false, orders: orders);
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
      // Refresh listings and orders
      await loadMarketplaceListings(); 
      await loadMyOrders();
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
