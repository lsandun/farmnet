import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/farmer_repository.dart';

// State Class
class ListingState {
  final bool isLoading;
  final List<dynamic> listings;
  final String? error;

  ListingState({
    this.isLoading = false,
    this.listings = const [],
    this.error,
  });

  ListingState copyWith({
    bool? isLoading,
    List<dynamic>? listings,
    String? error,
  }) {
    return ListingState(
      isLoading: isLoading ?? this.isLoading,
      listings: listings ?? this.listings,
      error: error ?? this.error, // If error is explicit null, it remains null. Logic below handles clearing.
    );
  }
}

// Notifier
class ListingNotifier extends StateNotifier<ListingState> {
  final FarmerRepository _repository;
  final String? _userId;

  ListingNotifier(this._repository, this._userId) : super(ListingState());

  Future<void> loadListings() async {
    if (_userId == null) {
       // Ideally we shouldn't be here if not logged in, but just in case
        state = state.copyWith(error: "User ID not found");
        return;
    }
    state = state.copyWith(isLoading: true, error: null);
    try {
      final listings = await _repository.getMyListings(userId: _userId);
      state = state.copyWith(isLoading: false, listings: listings);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<bool> addListing({
    required String title,
    required String description,
    required double quantity,
    required double price,
    double minOrderQty = 1.0,
    required int categoryId,
    required String unit,
    required String currency,
    required String pickupLocation,
    required String pickupDistrict,
    required String harvestDate,
    required String expiryDate,
    File? image,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.createListing(
        title: title,
        description: description,
        quantity: quantity,
        price: price,
        minOrderQty: minOrderQty,
        categoryId: categoryId,
        unit: unit,
        currency: currency,
        pickupLocation: pickupLocation,
        pickupDistrict: pickupDistrict,
        harvestDate: harvestDate,
        expiryDate: expiryDate,
        image: image,
      );
      // Refresh list on success
      await loadListings();
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> deleteListing(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.deleteListing(id);
      await loadListings(); // Refresh list
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }
}

// Provider
final listingProvider = StateNotifierProvider<ListingNotifier, ListingState>((ref) {
  final repository = ref.watch(farmerRepositoryProvider);
  final userId = ref.watch(authProvider).userId;
  return ListingNotifier(repository, userId);
});
