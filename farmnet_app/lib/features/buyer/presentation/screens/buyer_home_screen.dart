import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/districts.dart';
import '../../../../core/constants/app_urls.dart';
import '../providers/buyer_provider.dart';

class BuyerHomeScreen extends ConsumerStatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  ConsumerState<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends ConsumerState<BuyerHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedDistrict;

  @override
  void initState() {
    super.initState();
    // Initial fetch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(buyerProvider.notifier).loadMarketplaceListings();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    ref.read(buyerProvider.notifier).loadMarketplaceListings(
      searchQuery: _searchController.text.trim(),
      district: _selectedDistrict,
    );
  }

  void _onDistrictChanged(String? newValue) {
    setState(() {
      _selectedDistrict = newValue;
    });
    ref.read(buyerProvider.notifier).loadMarketplaceListings(
      searchQuery: _searchController.text.trim(),
      district: _selectedDistrict,
    );
  }

  void _addListingDemo() {
     // Placeholder for demo purposes or if user role allows
  }

  @override
  Widget build(BuildContext context) {
    final buyerState = ref.watch(buyerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marketplace'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _onSearchChanged(), // Reload with current filters
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Section
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.white,
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search vegetables, fruits...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
                  ),
                  onSubmitted: (_) => _onSearchChanged(),
                ),
                const SizedBox(height: 12),
                // District Filter
                DropdownButtonFormField<String>(
                  value: _selectedDistrict,
                  decoration: InputDecoration(
                    labelText: 'Filter by District',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Districts')),
                    ...sriLankaDistricts.map((d) => DropdownMenuItem(value: d, child: Text(d))),
                  ],
                  onChanged: _onDistrictChanged,
                ),
              ],
            ),
          ),
          
          // Listings Grid
          Expanded(
            child: buyerState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : buyerState.listings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.store_mall_directory_outlined, size: 60, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          'No listings found.',
                          style: TextStyle(color: Colors.grey[600], fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async {
                       _onSearchChanged();
                    },
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.75, // Adjust as needed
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
    // Image Logic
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
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.grey[200],
                child: imageUrl != null
                  ? Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, color: Colors.grey),
                    )
                  : const Icon(Icons.image, color: Colors.grey),
              ),
            ),
            // Details
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    listing['title'] ?? 'No Title',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${listing['quantity']} ${listing['unit']}',
                    style: TextStyle(color: Colors.grey[700], fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${listing['currency']} ${listing['price_per_unit']}',
                        style: TextStyle(
                          color: Colors.green[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                   const SizedBox(height: 4),
                  if (listing['pickup_district'] != null)
                   Row(
                    children: [
                       Icon(Icons.location_on, size: 12, color: Colors.grey),
                       SizedBox(width: 4),
                       Expanded(
                         child: Text(
                          listing['pickup_district'],
                          style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                          overflow: TextOverflow.ellipsis,
                          ),
                       ),
                    ],
                   )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
