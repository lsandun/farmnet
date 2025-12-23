import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'farmer/farmer_listings_tab.dart';
import 'farmer/farmer_orders_tab.dart';
import 'farmer/farmer_profile_tab.dart';
import 'package:go_router/go_router.dart';
import '../../../../features/profile/data/profile_provider.dart';

class FarmerDashboardScreen extends ConsumerStatefulWidget {
  const FarmerDashboardScreen({super.key});

  @override
  ConsumerState<FarmerDashboardScreen> createState() => _FarmerDashboardScreenState();
}

class _FarmerDashboardScreenState extends ConsumerState<FarmerDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = const [
    FarmerListingsTab(),
    FarmerOrdersTab(),
    FarmerProfileTab(),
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
        title: const Text('Farmer Dashboard'),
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
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grass),
            label: 'My Harvest',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: 'Orders',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
