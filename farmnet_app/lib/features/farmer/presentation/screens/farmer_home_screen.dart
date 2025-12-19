import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_urls.dart';
import '../providers/listing_provider.dart';
import '../providers/farmer_provider.dart';
import '../providers/dashboard_tab_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/farmer_repository.dart';

class FarmerHomeScreen extends ConsumerStatefulWidget {
  const FarmerHomeScreen({super.key});

  @override
  ConsumerState<FarmerHomeScreen> createState() => _FarmerHomeScreenState();
}

class _FarmerHomeScreenState extends ConsumerState<FarmerHomeScreen> {
  
  @override
  void initState() {
    super.initState();
    // Ensure data is loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(listingProvider.notifier).loadListings();
      // We rely on the parent or this widget to trigger order load. 
      // farmerOrdersProvider is auto-dispose, so we might need to watch it or refresh it.
      ref.refresh(farmerOrdersProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final listingState = ref.watch(listingProvider);
    final ordersAsync = ref.watch(farmerOrdersProvider);

    // Calculate Stats
    final activeListingsCount = listingState.listings.where((l) {
      final status = (l['status'] ?? 'posted').toString().toLowerCase();
      return status == 'active' || status == 'posted';
    }).length;
    
    // Default 0 until loaded
    int pendingOrdersCount = 0;
    int completedOrdersCount = 0;
    List<dynamic> pendingOrders = [];

    ordersAsync.whenData((orders) {
      pendingOrdersCount = orders.where((o) => o['status'] == 'pending').length;
      completedOrdersCount = orders.where((o) => o['status'] == 'completed' || o['status'] == 'delivered').length;
      pendingOrders = orders.where((o) => o['status'] == 'pending').take(3).toList();
    });

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, ${user?.name?.split(' ')[0] ?? "Farmer"} 👋', 
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)
                    ),
                    const Text('Welcome back to your farm!', style: TextStyle(color: Colors.grey)),
                  ],
                ),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.green,
                  backgroundImage: user?.profileImage != null
                      ? NetworkImage('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/${user!.profileImage}')
                      : null,
                  child: user?.profileImage == null
                      ? const Icon(Icons.person, color: Colors.white)
                      : null,
                )
              ],
            ),
            const SizedBox(height: 24),

            // Stats Row
            Row(
              children: [
                _buildStatCard(
                  'Active Listings', 
                  activeListingsCount.toString(), 
                  Icons.inventory_2, 
                  Colors.blue,
                  onTap: () => ref.read(dashboardTabProvider.notifier).state = 1, // Go to My Stock
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  'Pending Orders', 
                  pendingOrdersCount.toString(), 
                  Icons.pending_actions, 
                  Colors.orange,
                  onTap: () => context.push('/order-history?filter=pending'),
                ),
                const SizedBox(width: 12),
                _buildStatCard(
                  'Completed', 
                  completedOrdersCount.toString(), 
                  Icons.check_circle, 
                  Colors.green,
                  onTap: () => context.push('/order-history?filter=completed'),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Incoming Requests Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Incoming Requests', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () {
                     // Navigate to Orders Tab (index 2)
                     // Since we are inside a hierarchy, accessing parent TabController or index requires callback or notification.
                     // checks implementation of FarmerDashboard to see how to switch tabs.
                  }, 
                  child: const Text('View All')
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Pending Orders List
            ordersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => const Text('Failed to load orders'),
              data: (orders) {
                if(pendingOrders.isEmpty) {
                  return Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(12)),
                    child: const Center(child: Text('No pending requests', style: TextStyle(color: Colors.grey))),
                  );
                }
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pendingOrders.length,
                  itemBuilder: (context, index) {
                    final order = pendingOrders[index];
                    return _buildOrderRequestCard(context, ref, order);
                  },
                );
              }
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, {VoidCallback? onTap}) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 8),
                Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
                const SizedBox(height: 4),
                Text(title, style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)), textAlign: TextAlign.center, maxLines: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderRequestCard(BuildContext context, WidgetRef ref, dynamic order) {
     final listing = order['listing'] ?? {};
     final buyer = order['buyer'] ?? {};
     final title = listing['title'] ?? 'Product';
     final qty = order['quantity'] ?? 0;
     final total = order['total_amount'] ?? 0;

     return Card(
       margin: const EdgeInsets.only(bottom: 12),
       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
       child: Padding(
         padding: const EdgeInsets.all(12),
         child: Column(
           children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                     Text('Qty: $qty • Total: LKR $total', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                   ],
                 ),
                 Chip(
                   label: const Text('PENDING', style: TextStyle(color: Colors.white, fontSize: 10)),
                   backgroundColor: Colors.orange,
                   visualDensity: VisualDensity.compact,
                 )
               ],
             ),
             const SizedBox(height: 12),
             Row(
               children: [
                 Expanded(
                   child: OutlinedButton(
                     onPressed: () async {
                       try {
                         final orderId = order['id'];
                         await ref.read(farmerRepositoryProvider).updateOrderStatus(orderId, 'cancelled');
                         
                         if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Order Declined'), backgroundColor: Colors.red),
                           );
                           ref.refresh(farmerOrdersProvider);
                         }
                       } catch (e) {
                         if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(content: Text('Failed to decline: $e'), backgroundColor: Colors.red),
                           );
                         }
                       }
                     },
                     style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red), foregroundColor: Colors.red),
                     child: const Text('Decline'),
                   ),
                 ),
                 const SizedBox(width: 12),
                 Expanded(
                   child: ElevatedButton(
                     onPressed: () async {
                       try {
                         final orderId = order['id'];
                         await ref.read(farmerRepositoryProvider).updateOrderStatus(orderId, 'ready_for_pickup');
                         
                         if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Order Accepted! Marked Ready for Transport.'), backgroundColor: Colors.green),
                           );
                           ref.refresh(farmerOrdersProvider);
                         }
                       } catch (e) {
                         if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(content: Text('Failed to accept: $e'), backgroundColor: Colors.red),
                           );
                         }
                       }
                     },
                     style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                     child: const Text('Accept'),
                   ),
                 ),
               ],
             )
           ],
         ),
       ),
     );
  }
}
