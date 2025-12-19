import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_urls.dart';
import '../../../../core/presentation/widgets/empty_state_widget.dart';
import '../../../../core/presentation/widgets/loading_shimmer.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/buyer_provider.dart';

class BuyerHomeScreen extends ConsumerStatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  ConsumerState<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends ConsumerState<BuyerHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  
  // Filter State
  String? _selectedDistrict;
  RangeValues _priceRange = const RangeValues(0, 10000); // 0 to 10k LKR
  double _minQty = 0;
  String _sortBy = 'newest';

  // Sri Lankan Districts for dropdown
  static const List<String> sriLankaDistricts = [
    'Ampara', 'Anuradhapura', 'Badulla', 'Batticaloa', 'Colombo', 'Galle', 'Gampaha', 'Hambantota',
    'Jaffna', 'Kalutara', 'Kandy', 'Kegalle', 'Kilinochchi', 'Kurunegala', 'Mannar', 'Matale',
    'Matara', 'Monaragala', 'Mullaitivu', 'Nuwara Eliya', 'Polonnaruwa', 'Puttalam', 'Ratnapura',
    'Trincomalee', 'Vavuniya'
  ];

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchListings());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }
  
  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _fetchListings();
    });
  }

  Future<void> _fetchListings() async {
    // Explicitly returning future for RefreshIndicator
    await ref.read(buyerProvider.notifier).loadMarketplaceListings(
      searchQuery: _searchController.text.trim(),
      district: _selectedDistrict,
      minPrice: _priceRange.start > 0 ? _priceRange.start : null,
      maxPrice: _priceRange.end < 10000 ? _priceRange.end : null,
      minQty: _minQty > 0 ? _minQty : null,
      sortBy: _sortBy,
    );
  }

  void _openFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(24.0),
              height: MediaQuery.of(context).size.height * 0.7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       Text('Filters', style: Theme.of(context).textTheme.titleLarge),
                       IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                     ],
                   ),
                   const Divider(),
                   Expanded(
                     child: ListView(
                       children: [
                         // District
                         const Text('District', style: TextStyle(fontWeight: FontWeight.bold)),
                         DropdownButton<String>(
                           isExpanded: true,
                           value: _selectedDistrict,
                           hint: const Text('All Districts'),
                           items: [
                             const DropdownMenuItem(value: null, child: Text('All Districts')),
                             ...sriLankaDistricts.map((d) => DropdownMenuItem(value: d, child: Text(d))),
                           ],
                           onChanged: (val) => setSheetState(() => _selectedDistrict = val),
                         ),
                         const SizedBox(height: 20),

                         // Price Range
                         Text('Price Range (LKR): ${_priceRange.start.toInt()} - ${_priceRange.end.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                         RangeSlider(
                           values: _priceRange,
                           min: 0,
                           max: 10000,
                           divisions: 100,
                           labels: RangeLabels('${_priceRange.start.toInt()}', '${_priceRange.end.toInt()}'),
                           activeColor: Colors.green,
                           onChanged: (val) => setSheetState(() => _priceRange = val),
                         ),
                         const SizedBox(height: 20),
                         
                         // Min Quantity
                         Text('Minimum Quantity (kg): ${_minQty.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                         Slider(
                           value: _minQty,
                           min: 0,
                           max: 500,
                           divisions: 50,
                           label: '${_minQty.toInt()}',
                           activeColor: Colors.green,
                           onChanged: (val) => setSheetState(() => _minQty = val),
                         ),
                         const SizedBox(height: 20),

                         // Sort By
                         const Text('Sort By', style: TextStyle(fontWeight: FontWeight.bold)),
                         Wrap(
                           spacing: 8,
                           children: [
                             ChoiceChip(
                               label: const Text('Newest'),
                               selected: _sortBy == 'newest',
                               onSelected: (b) => b ? setSheetState(() => _sortBy = 'newest') : null,
                             ),
                             ChoiceChip(
                               label: const Text('Price: Low to High'),
                               selected: _sortBy == 'price_asc',
                               onSelected: (b) => b ? setSheetState(() => _sortBy = 'price_asc') : null,
                             ),
                             ChoiceChip(
                               label: const Text('Price: High to Low'),
                               selected: _sortBy == 'price_desc',
                               onSelected: (b) => b ? setSheetState(() => _sortBy = 'price_desc') : null,
                             ),
                           ],
                         ),
                       ],
                     ),
                   ),
                   const SizedBox(height: 16),
                   Row(
                     children: [
                       Expanded(
                         child: OutlinedButton(
                           onPressed: () {
                             setSheetState(() {
                               _selectedDistrict = null;
                               _priceRange = const RangeValues(0, 10000);
                               _minQty = 0;
                               _sortBy = 'newest';
                             });
                           },
                           child: const Text('Reset'),
                         ),
                       ),
                       const SizedBox(width: 16),
                       Expanded(
                         child: ElevatedButton(
                           onPressed: () {
                             Navigator.pop(context);
                             _fetchListings();
                           },
                           style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                           child: const Text('Apply Filters'),
                         ),
                       ),
                     ],
                   ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final buyerState = ref.watch(buyerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search vegetables, fruits...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onSubmitted: (_) => _fetchListings(),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: _openFilterSheet,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12), // Square shape roughly
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: const Icon(Icons.tune, color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
          
          // Listings Grid with Pull-to-Refresh
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchListings,
              color: Colors.green,
              child: buyerState.isLoading
                ? const ListingShimmer() // Loading State
                : buyerState.listings.isEmpty
                  ? EmptyStateWidget( // Empty State
                      message: 'No listings found.', 
                      subtitle: 'Try adjusting your filters or search query.',
                      onRefresh: () {
                         // Reset filters simple way
                         setState(() {
                           _searchController.clear();
                           _selectedDistrict = null;
                           _priceRange = const RangeValues(0, 10000);
                           _minQty = 0;
                           _sortBy = 'newest';
                         });
                         _fetchListings();
                      },
                    )
                  : GridView.builder(
                      physics: const AlwaysScrollableScrollPhysics(), // Important for RefreshIndicator in list
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.7, // Taller cards to prevent overflow
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: buyerState.listings.length,
                      itemBuilder: (context, index) {
                        final listing = buyerState.listings[index];
                        return _ListingCard(listing: listing);
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  final Map<String, dynamic> listing;

  const _ListingCard({required this.listing});

  @override
  Widget build(BuildContext context) {
    // Image parsing logic
    String? imageUrl;
    if (listing['images'] != null && (listing['images'] as List).isNotEmpty) {
       final firstImage = listing['images'][0];
       if (firstImage is String) imageUrl = firstImage;
       else if (firstImage is Map) imageUrl = firstImage['image_path'] ?? firstImage['url'];
    } else {
      imageUrl = listing['image_url'];
    }
    if (imageUrl != null && !imageUrl.startsWith('http')) {
       imageUrl = '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl';
    }

    return GestureDetector(
      onTap: () {
        context.push('/listing-detail', extra: listing);
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Expanded(
               child: Container(
                 width: double.infinity,
                 color: Colors.grey[200],
                 child: imageUrl != null 
                   ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image))
                   : const Icon(Icons.image, color: Colors.grey),
               ),
             ),
             Padding(
               padding: const EdgeInsets.all(8.0),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                    Text(listing['title'] ?? 'No Title', style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${listing['currency']} ${listing['price_per_unit']}/${listing['unit']}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text('${listing['pickup_district'] ?? ''}', style: const TextStyle(fontSize: 10, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                 ],
               ),
             ),
          ],
        ),
      ),
    );
  }
}
