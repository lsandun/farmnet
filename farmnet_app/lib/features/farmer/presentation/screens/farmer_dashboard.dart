import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_urls.dart';
import '../providers/listing_provider.dart';
import '../providers/farmer_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/farmer_repository.dart';
import 'farmer_home_screen.dart';
import '../../../../core/presentation/widgets/loading_shimmer.dart';
import '../../../../core/presentation/widgets/empty_state_widget.dart';

import '../providers/dashboard_tab_provider.dart';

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
      // Reset tab on init if desired, or persist. Resetting ensures consistent "Home" entry.
      // ref.read(dashboardTabProvider.notifier).state = 0; 
    });
  }

  void _onItemTapped(int index) {
    ref.read(dashboardTabProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(dashboardTabProvider);

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: const [
          FarmerHomeScreen(),
          _MyStockTab(),
          _OrdersTab(),
          _ProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory), label: 'My Stock'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: selectedIndex,
        selectedItemColor: Colors.green[800],
        onTap: _onItemTapped,
      ),
      floatingActionButton: selectedIndex == 1 
        ? FloatingActionButton(
            onPressed: () => context.push('/add-listing'),
            backgroundColor: Colors.green[700],
            child: const Icon(Icons.add, color: Colors.white),
          ) 
        : null,
    );
  }
}

// --- TAB COMPONENTS ---

class _MyStockTab extends ConsumerWidget {
  const _MyStockTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingState = ref.watch(listingProvider);
    
    return Scaffold(
      appBar: AppBar(title: const Text('My Stock'), automaticallyImplyLeading: false),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(listingProvider),
        child: listingState.isLoading
          ? const ListingShimmer()
          : listingState.listings.isEmpty
              ? EmptyStateWidget(
                  message: "You haven't added any harvest yet.",
                  icon: Icons.grass,
                  onRefresh: () => context.push('/add-listing'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: listingState.listings.length,
                  itemBuilder: (context, index) {
                    final item = listingState.listings[index];
                    final title = item['title'] ?? 'No Title';
                    final price = item['price_per_unit']?.toString() ?? item['price']?.toString() ?? '0';
                    final quantity = item['quantity']?.toString() ?? '0';
                    final unit = item['unit'] ?? 'kg';
                    final currency = item['currency'] ?? 'LKR';
                    final status = item['status'] ?? 'Active';
      
                    String? imageUrl;
                    if (item['images'] != null && (item['images'] as List).isNotEmpty) {
                      final firstImage = item['images'][0];
                      if (firstImage is String) imageUrl = firstImage;
                      else if (firstImage is Map) imageUrl = firstImage['image_path'] ?? firstImage['url'];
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
                        child: Row(
                          children: [
                            // Image
                            ClipRRect(
                              borderRadius: const BorderRadius.horizontal(left: Radius.circular(12)),
                              child: Container(
                                width: 100, height: 100,
                                color: Colors.grey[200],
                                child: imageUrl != null 
                                  ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image))
                                  : const Icon(Icons.image, color: Colors.grey),
                              ),
                            ),
                            // Details
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    const SizedBox(height: 4),
                                    Text('$quantity $unit Available', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                    const SizedBox(height: 8),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('$currency $price', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4)),
                                          child: Text(status, style: TextStyle(fontSize: 10, color: Colors.green[800])),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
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

class _OrdersTab extends ConsumerWidget {
  const _OrdersTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(farmerOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Incoming Orders'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh), 
            onPressed: () => ref.refresh(farmerOrdersProvider)
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(farmerOrdersProvider),
        child: ordersAsync.when(
          data: (orders) => orders.isEmpty
            ? const EmptyStateWidget(
                message: "No orders yet.",
                icon: Icons.shopping_bag_outlined,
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
                final totalAmount = order['total_amount']?.toString() ?? '0.00';
                final currency = listing['currency'] ?? 'LKR';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    title: Text(listingName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Qty: $quantity $unit • $currency $totalAmount'),
                    leading: CircleAvatar(
                      backgroundColor: status == 'pending' ? Colors.orange[100] : Colors.green[100],
                      child: Icon(Icons.shopping_bag, color: status == 'pending' ? Colors.orange : Colors.green, size: 20),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Buyer: $buyerName'),
                            Text('Contact: ${buyer['email'] ?? 'N/A'}'),
                            const SizedBox(height: 16),
                            if (status == 'pending')
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      await ref.read(farmerRepositoryProvider).updateOrderStatus(order['id'], 'ready_for_pickup');
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked Ready!')));
                                        ref.refresh(farmerOrdersProvider);
                                      }
                                    } catch (e) {/*Error*/}
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                                  child: const Text('Mark Ready for Pickup', style: TextStyle(color: Colors.white)),
                                ),
                              )
                            else 
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(8),
                                alignment: Alignment.center,
                                color: Colors.grey[100],
                                child: Text('Status: ${status.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              )
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        loading: () => const ListingShimmer(),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    ),
    );
  }
}

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    return Scaffold(
      appBar: AppBar(title: const Text('Farmer Profile'), automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.green,
              backgroundImage: user?.profileImage != null
                  ? NetworkImage('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/${user!.profileImage}')
                  : null,
              child: user?.profileImage == null
                  ? const Icon(Icons.agriculture, size: 50, color: Colors.white)
                  : null,
            ),
             const SizedBox(height: 16),
             Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(user?.name ?? 'Farmer', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => context.push('/edit-profile'),
                    tooltip: 'Edit Profile',
                  ),
                ],
              ),
            Text(user?.email ?? '', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            if (user?.phone != null)
              Text(user!.phone!, style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 8),
            if (user?.farmerDetails?['location_address'] != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  user!.farmerDetails!['location_address'], 
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 32),
            
            // Menu
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
               onTap: () => context.push('/settings'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
               onTap: () => context.push('/support'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Order History'),
               onTap: () => context.push('/order-history'),
            ),
             const Divider(),
             const SizedBox(height: 24),
             
             SizedBox(
               width: double.infinity,
               child: ElevatedButton.icon(
                 onPressed: () => ref.read(authProvider.notifier).logout(),
                 style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white, padding: const EdgeInsets.all(16)),
                 icon: const Icon(Icons.logout),
                 label: const Text('Logout'),
               ),
             )
          ],
        ),
      ),
    );
  }
}
