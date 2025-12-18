import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/buyer_provider.dart';
import '../../../../core/constants/app_urls.dart';

class BuyerDashboard extends ConsumerStatefulWidget {
  const BuyerDashboard({super.key});

  @override
  ConsumerState<BuyerDashboard> createState() => _BuyerDashboardState();
}

class _BuyerDashboardState extends ConsumerState<BuyerDashboard> {

  @override
  void initState() {
    super.initState();
    // Load listings when dashboard mounts
    Future.microtask(() => ref.read(buyerProvider.notifier).loadMarketplaceListings());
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
            onPressed: () {
              ref.read(buyerProvider.notifier).loadMarketplaceListings();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: buyerState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : buyerState.error != null
              ? Center(child: Text('Error: ${buyerState.error}'))
              : buyerState.listings.isEmpty
                  ? const Center(child: Text('No listings available in the marketplace.'))
                  : RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(buyerProvider.notifier).loadMarketplaceListings();
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: buyerState.listings.length,
                        itemBuilder: (context, index) {
                          final item = buyerState.listings[index];
                          
                          // Parse Data
                          final title = item['title'] ?? 'No Title';
                          final price = item['price_per_unit']?.toString() ?? item['price']?.toString() ?? '0';
                          final quantity = item['quantity']?.toString() ?? '0';
                          final unit = item['unit'] ?? 'kg';
                          final currency = item['currency'] ?? 'LKR';
                          
                          // Image parsing (Same as FarmerDashboard)
                          String? imageUrl;
                          if (item['images'] != null && (item['images'] as List).isNotEmpty) {
                             final firstImage = item['images'][0];
                             if (firstImage is String) {
                               imageUrl = firstImage;
                             } else if (firstImage is Map) {
                               imageUrl = firstImage['image_path'] ?? firstImage['url'];
                             }
                          } else {
                            imageUrl = item['image_url'];
                          }

                          if (imageUrl != null && !imageUrl.startsWith('http')) {
                             imageUrl = '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl';
                          }

                          return InkWell(
                            onTap: () => context.push('/listing-detail', extra: item),
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (imageUrl != null)
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                      child: Image.network(
                                        imageUrl,
                                        height: 150,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          height: 150, 
                                          color: Colors.grey[200],
                                          child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                                        ),
                                      ),
                                    )
                                  else
                                    Container(
                                      height: 150,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                      ),
                                      child: const Center(child: Icon(Icons.image, size: 50, color: Colors.grey)),
                                    ),
                                  
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '$currency $price / $unit',
                                              style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              '$quantity $unit Available',
                                              style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
