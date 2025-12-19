import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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

                String? imageUrl;
                if (listing['images'] != null && (listing['images'] as List).isNotEmpty) {
                    final firstImage = listing['images'][0];
                    if (firstImage is String) imageUrl = firstImage;
                    else if (firstImage is Map) imageUrl = firstImage['image_path'] ?? firstImage['url'];
                }

                Color statusColor;
                Color statusBgColor;
                if (status == 'pending') {
                   statusColor = Colors.orange[800]!;
                   statusBgColor = Colors.orange[50]!;
                } else if (status == 'completed' || status == 'delivered') {
                   statusColor = Colors.green[800]!;
                   statusBgColor = Colors.green[50]!;
                } else if (status == 'cancelled') {
                   statusColor = Colors.red[800]!;
                   statusBgColor = Colors.red[50]!;
                } else {
                   statusColor = Colors.blue[800]!;
                   statusBgColor = Colors.blue[50]!;
                }
                
                final dateCreated = DateTime.tryParse(order['created_at'] ?? '');
                final formattedDate = dateCreated != null ? DateFormat('MMM dd, yyyy').format(dateCreated) : '';

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: InkWell(
                    onTap: () => context.push('/farmer-order-detail', extra: order),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          // Product Image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 80, height: 80,
                              color: Colors.grey[200],
                              child: imageUrl != null 
                                ? Image.network('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl', fit: BoxFit.cover,
                                   errorBuilder: (_,__,___) => const Icon(Icons.shopping_bag, color: Colors.grey))
                                : const Icon(Icons.shopping_bag, color: Colors.grey),
                            ),
                          ),
                          const SizedBox(width: 16),
                          
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(listingName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 4),
                                Text('$quantity $unit • $currency $totalAmount', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: statusBgColor,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: statusColor.withOpacity(0.3)),
                                  ),
                                  child: Text(
                                    status.toUpperCase(),
                                    style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Date
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                               Text(formattedDate, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                               const SizedBox(height: 8),
                               const Icon(Icons.chevron_right, color: Colors.grey),
                            ],
                          )
                        ],
                      ),
                    ),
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
             ListTile(
              leading: const Icon(Icons.rate_review),
              title: const Text('My Reviews'),
              onTap: () => context.push('/farmer-reviews'),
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
