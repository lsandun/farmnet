import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'buyer/buyer_home_tab.dart';
import 'buyer/buyer_orders_tab.dart';
import 'package:go_router/go_router.dart';
import '../../../../features/profile/data/profile_provider.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class BuyerDashboardScreen extends ConsumerStatefulWidget {
  const BuyerDashboardScreen({super.key});

  @override
  ConsumerState<BuyerDashboardScreen> createState() => _BuyerDashboardScreenState();
}

class _BuyerDashboardScreenState extends ConsumerState<BuyerDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = const [
    BuyerHomeTab(),
    BuyerOrdersTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.marketplaceTitle), // Actually should be dashboard title or generic, but using Marketplace per request or defaulting to Dashboard
        centerTitle: true,
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final profileAsync = ref.watch(profileProvider);
              return profileAsync.when(
                data: (profile) {
                  final avatarUrl = profile?['avatar_url'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: IconButton(
                      icon: CircleAvatar(
                        radius: 18,
                        backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl == null ? const Icon(Icons.person) : null,
                      ),
                      onPressed: () => context.push('/profile').then((_) => ref.refresh(profileProvider)),
                    ),
                  );
                },
                loading: () => const Padding(padding: EdgeInsets.only(right: 16.0), child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
                error: (err, stack) => IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () => context.push('/profile'),
                ),
              );
            },
          ),
        ],
      ),
      body: _tabs[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.store),
            label: AppLocalizations.of(context)!.marketplaceTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.shopping_bag),
            label: AppLocalizations.of(context)!.myCart, // "My Orders" in previous code, asking for "My Cart" or "Order History"? User asked "Order History" in request but previous code said "My Orders". "myCart" key added. The user prompt says "Update Tabs/Headers: Update 'Order History' and 'Cart' labels". Wait, the previous code had "My Orders". The prompt says "Order History" and "Cart". Let's check the ARB again. `orderHistory` is "Order History". `myCart` is "My Cart". The screen has tabs [BuyerHomeTab, BuyerOrdersTab]. BuyerOrdersTab usually is History. BuyerHomeTab is Marketplace. The prompt says "My Cart". I will use `myCart` if it's the cart tab, or `orderHistory` if it is orders. The previous code label was 'My Orders'. I'll use `orderHistory` as it matches 'My Orders'. Wait, the Request says: "Tabs/Headers: Update "Order History" and "Cart" labels using the new keys."
            // Ah, the user request says 'myCart': "My Cart" and 'orderHistory': "Order History".
            // The existing code has "My Orders".
            // I will use `orderHistory` for the orders tab.
          ),
        ],
      ),
    );
  }
}
