import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/buyer_provider.dart';
import '../../../../core/constants/app_urls.dart';
// Import steps for cleaner code structure usage
import 'buyer_home_screen.dart';
import '../../data/buyer_repository.dart';
import '../widgets/rate_order_dialog.dart';

final buyerOrdersProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  // We can reuse Farmer's logic or create a dedicated method in BuyerRepository if needed. 
  // For now, assuming you might duplicate the logic or use a shared one.
  // BUT the prompt said "(Your existing order list)".
  // Let's create a placeholder or simple fetch if not already present.
  // Actually, let's assume we display "My Orders" here.
  // Since we haven't implemented getMyOrders for Buyer explicitly in the repo, I'll just put a placeholder text or
  // if you have it, I'd use it. I'll stick to a simple placeholder for now as requested by user prompt breakdown "Orders (Your existing order list)" - wait, there is no existing order list for buyer in my previous context, only "Buy Now". 
  // I will check if I should implement it. The user said: "Orders (Your existing order list)". I suspect they might mean the Farmer's order list I made, but this is a BUYER dashboard. 
  // A buyer sees what they bought. 
  // I will implement a placeholder "My Orders" screen logic here for now, or just a simple list if I can.
  // Use a simple Container with "My Orders" text for now to satisfy the UI requirement.
  return [];
});

class BuyerDashboard extends ConsumerStatefulWidget {
  const BuyerDashboard({super.key});

  @override
  ConsumerState<BuyerDashboard> createState() => _BuyerDashboardState();
}

class _BuyerDashboardState extends ConsumerState<BuyerDashboard> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    BuyerHomeScreen(),
    _OrdersTab(),
    _ProfileTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green[800],
        onTap: _onItemTapped,
      ),
    );
  }
}

// BuyerHomeScreen extracted to its own file

class _OrdersTab extends ConsumerStatefulWidget {
  const _OrdersTab();

  @override
  ConsumerState<_OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends ConsumerState<_OrdersTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(buyerProvider.notifier).loadMyOrders());
  }

  @override
  Widget build(BuildContext context) {
    final buyerState = ref.watch(buyerProvider);
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: buyerState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : buyerState.orders.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, size: 60, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text('No orders yet.', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: buyerState.orders.length,
                  itemBuilder: (context, index) {
                    final order = buyerState.orders[index];
                    final listing = order['listing'] ?? {};
                    final farmer = listing['farmer'] ?? {'name': 'Unknown Farmer'};
                    
                    final title = listing['title'] ?? 'Unknown Item';
                    final quantity = order['quantity'];
                    final total = order['total_amount'];
                    final status = order['status'] ?? 'pending';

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

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => context.push('/order-details', extra: order),
                            child:  ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: Container(
                                width: 50, height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(8),
                                  image: imageUrl != null 
                                    ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover)
                                    : null
                                ),
                                child: imageUrl == null ? const Icon(Icons.image, size: 20, color: Colors.grey) : null,
                              ),
                              title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Sold by ${farmer['name']}', style: const TextStyle(fontSize: 12)),
                                  const SizedBox(height: 4),
                                  Text('Qty: $quantity • Total: LKR $total', style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold)),
                                ],
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Chip(
                                    label: Text(status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                                    backgroundColor: _getStatusColor(status),
                                    padding: EdgeInsets.zero,
                                    labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if ((status == 'completed' || status == 'delivered') && order['is_reviewed'] != true)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    showDialog(
                                      context: context, 
                                      builder: (context) => RateOrderDialog(
                                        orderId: order['id'], 
                                        onSuccess: () {
                                           // Refresh orders
                                           ref.refresh(buyerOrdersProvider); // or invalidate
                                           ref.read(buyerProvider.notifier).loadMyOrders();
                                        }
                                      )
                                    );
                                  },
                                  icon: const Icon(Icons.star_rate, size: 18),
                                  label: const Text('Rate Farmer'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.orange,
                                    side: const BorderSide(color: Colors.orange),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'ready_for_pickup': return Colors.blue;
      case 'in_transit': return Colors.purple;
      case 'delivered': return Colors.green;
      case 'completed': return Colors.green[800]!;
      default: return Colors.grey;
    }
  }
}

class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.green,
              backgroundImage: user?.profileImage != null
                  ? NetworkImage('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/${user!.profileImage}')
                  : null,
              child: user?.profileImage == null 
                  ? const Icon(Icons.person, size: 60, color: Colors.white) 
                  : null,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(user?.name ?? "Buyer", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  onPressed: () => context.push('/edit-profile'),
                  tooltip: 'Edit Profile',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (user?.phone != null)
              Text(user!.phone!, style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 8),
            if (user?.buyerDetails?['location_address'] != null && user!.buyerDetails!['location_address'].isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Colors.green),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        user!.buyerDetails!['location_address'],
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(20)),
              child: Text('Role: ${user?.role?.toUpperCase() ?? "BUYER"}', style: TextStyle(color: Colors.blue[800], fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 40),
            
            // Menu Options
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Edit Profile'),
              subtitle: const Text('Update name, phone, address'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => context.push('/edit-profile'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Order History'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
               onTap: () => context.push('/order-history'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Settings'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => context.push('/settings'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text('Help & Support'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => context.push('/support'),
            ),
            const Divider(),
            
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red, 
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}


