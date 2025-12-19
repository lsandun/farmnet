import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/buyer_provider.dart';
import '../../../../core/constants/app_urls.dart';
// Import steps for cleaner code structure usage
import 'buyer_home_screen.dart';
import '../../data/buyer_repository.dart';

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

// Extracted BuyerHomeScreen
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

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _fetchListings());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _fetchListings() {
    ref.read(buyerProvider.notifier).loadMarketplaceListings(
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
          
          // Listings Grid
          Expanded(
            child: buyerState.isLoading
              ? const Center(child: CircularProgressIndicator())
              : buyerState.listings.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 60, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text('No listings found.', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                         TextButton(
                           onPressed: () {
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
                           child: const Text('Reset Search'),
                         ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: () async => _fetchListings(),
                    child: GridView.builder(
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
                      child: ListTile(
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
                        trailing: Chip(
                          label: Text(status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                          backgroundColor: _getStatusColor(status),
                          padding: EdgeInsets.zero,
                          labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.green,
                child: Icon(Icons.person, size: 60, color: Colors.white),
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
              if (user?.buyerDetails?['location_address'] != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    user!.buyerDetails!['location_address'], 
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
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
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {}, // Future implementation
              ),
              const Divider(),
              
              const Spacer(),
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
      ),
    );
  }
}


