import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_urls.dart';
import '../providers/listing_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/farmer_repository.dart';

final farmerOrdersProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final repository = ref.read(farmerRepositoryProvider);
  return await repository.getIncomingOrders();
});

class FarmerDashboard extends ConsumerStatefulWidget {
  const FarmerDashboard({super.key});

  @override
  ConsumerState<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends ConsumerState<FarmerDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(listingProvider.notifier).loadListings();
    });
  }

  @override
  Widget build(BuildContext context) {
    final listingState = ref.watch(listingProvider);
    final ordersAsync = ref.watch(farmerOrdersProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Farmer Dashboard'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'My Stock'),
              Tab(text: 'Orders'),
            ],
            labelColor: Colors.green,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.green,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                ref.invalidate(listingProvider);
                ref.invalidate(farmerOrdersProvider);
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
        body: TabBarView(
          children: [
            // Tab 1: My Stock (Existing Listings)
            listingState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : listingState.listings.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.list_alt, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            const Text(
                              'No listings yet.\nTap + to add one.',
                              textAlign: TextAlign.center,
                               style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: listingState.listings.length,
                        itemBuilder: (context, index) {
                          final item = listingState.listings[index];
                          final title = item['title'] ?? 'No Title';
                          final price = item['price_per_unit']?.toString() ??
                              item['price']?.toString() ??
                              '0';
                          final quantity = item['quantity']?.toString() ?? '0';
                          final unit = item['unit'] ?? 'kg';
                          final currency = item['currency'] ?? 'LKR';
                          final status = item['status'] ?? 'Active';

                          String? imageUrl;
                          if (item['images'] != null &&
                              (item['images'] as List).isNotEmpty) {
                            final firstImage = item['images'][0];
                            if (firstImage is String) {
                              imageUrl = firstImage;
                            } else if (firstImage is Map) {
                              imageUrl =
                                  firstImage['image_path'] ?? firstImage['url'];
                            }
                          } else {
                            imageUrl = item['image_url'];
                          }

                          if (imageUrl != null && !imageUrl.startsWith('http')) {
                            imageUrl = '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl';
                          }

                          return InkWell(
                            onTap: () =>
                                context.push('/listing-detail', extra: item),
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 16),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (imageUrl != null)
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(12)),
                                      child: Image.network(
                                        imageUrl,
                                        height: 150,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => Container(
                                          height: 150,
                                          color: Colors.grey[200],
                                          child: const Icon(Icons.broken_image,
                                              color: Colors.grey),
                                        ),
                                      ),
                                    )
                                  else
                                    Container(
                                      height: 150,
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: const BorderRadius.vertical(
                                            top: Radius.circular(12)),
                                      ),
                                      child: const Center(
                                          child: Icon(Icons.image,
                                              size: 50, color: Colors.grey)),
                                    ),
                                  Padding(
                                    padding: const EdgeInsets.all(12.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                title,
                                                style: const TextStyle(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.bold),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.green[100],
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                status,
                                                style: TextStyle(
                                                    color: Colors.green[800],
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                            '$currency $price / $unit  •  $quantity $unit Available'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

            // Tab 2: Orders (New View)
            ordersAsync.when(
              data: (orders) => orders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.shopping_basket_outlined,
                              size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          const Text(
                            'No orders yet.',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        final listing = order['listing'] ?? {};
                        final buyer = order['buyer'] ?? {};
                        
                        final listingName = listing['title'] ?? 'Unknown Item';
                        final quantity = order['quantity']?.toString() ?? '0';
                        final unit = listing['unit'] ?? 'kg';
                        final status = order['status'] ?? 'pending';
                        final buyerName = buyer['name'] ?? 'Unknown Buyer';
                        final buyerContact = buyer['email'] ?? 'No Contact';
                        final totalAmount = order['total_amount']?.toString() ?? '0.00';
                        final currency = listing['currency'] ?? 'LKR';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        listingName,
                                        style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: status == 'pending' ? Colors.orange[100] : Colors.green[100],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        status.toUpperCase(),
                                        style: TextStyle(
                                            color: status == 'pending' ? Colors.orange[800] : Colors.green[800],
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text('Qty: $quantity $unit  •  Total: $currency $totalAmount'),
                                const Divider(height: 24),
                                Row(
                                  children: [
                                    const Icon(Icons.person, size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text('Buyer: $buyerName', style: const TextStyle(fontWeight: FontWeight.w500)),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.email, size: 16, color: Colors.grey),
                                    const SizedBox(width: 8),
                                    Text('Contact: $buyerContact', style: TextStyle(color: Colors.grey[700])),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: status == 'pending' 
                                      ? () async {
                                          try {
                                            final orderId = order['id']; // Ensure ID is available
                                            await ref.read(farmerRepositoryProvider).updateOrderStatus(orderId, 'ready_for_pickup');
                                            
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Marked as Ready for Transport!'), backgroundColor: Colors.green),
                                              );
                                              ref.invalidate(farmerOrdersProvider); // Refresh list
                                            }
                                          } catch (e) {
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(content: Text('Failed to update status'), backgroundColor: Colors.red),
                                              );
                                            }
                                          }
                                        }
                                      : null, // Disable if not pending
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue[700],
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor: Colors.grey[300],
                                      disabledForegroundColor: Colors.grey[600],
                                    ),
                                    child: Text(
                                      status == 'ready_for_pickup' 
                                          ? 'Waiting for Transporter' 
                                          : status == 'driver_assigned'
                                              ? 'Driver Assigned'
                                              : 'Mark as Ready for Pickup'
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ],
        ),
        floatingActionButton: listingState.isLoading ? null : FloatingActionButton(
          onPressed: () {
            context.push('/add-listing');
          },
          backgroundColor: Colors.green[700],
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}
