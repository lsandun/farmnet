import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/transporter_provider.dart';
import '../../../../core/constants/districts.dart';
import '../../../../core/presentation/widgets/loading_shimmer.dart';
import '../../../../core/presentation/widgets/empty_state_widget.dart';
import '../../../../core/constants/app_urls.dart';

class TransporterDashboard extends ConsumerStatefulWidget {
  const TransporterDashboard({super.key});

  @override
  ConsumerState<TransporterDashboard> createState() => _TransporterDashboardState();
}

class _TransporterDashboardState extends ConsumerState<TransporterDashboard> {
  int _selectedIndex = 0;

  static const List<Widget> _pages = <Widget>[
    _FindJobsTab(),
    _MyDeliveriesTab(),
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
            icon: Icon(Icons.search),
            label: 'Find Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping),
            label: 'My Deliveries',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.blue[800],
        onTap: _onItemTapped,
      ),
    );
  }
}

// TAB 1: FIND JOBS
class _FindJobsTab extends ConsumerStatefulWidget {
  const _FindJobsTab();

  @override
  ConsumerState<_FindJobsTab> createState() => _FindJobsTabState();
}

class _FindJobsTabState extends ConsumerState<_FindJobsTab> {
  List<String> _selectedDistricts = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(transporterProvider.notifier).loadAvailableJobs());
  }

  void _showFilterDialog() {
    List<String> tempSelected = List.from(_selectedDistricts);
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filter by District'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: sriLankaDistricts.length,
                  itemBuilder: (context, index) {
                    final district = sriLankaDistricts[index];
                    return CheckboxListTile(
                      title: Text(district),
                      value: tempSelected.contains(district),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) tempSelected.add(district);
                          else tempSelected.remove(district);
                        });
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => setState(() => tempSelected.clear()),
                  child: const Text('Clear All'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    this.setState(() => _selectedDistricts = List.from(tempSelected));
                    Navigator.pop(context);
                  },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final transporterState = ref.watch(transporterProvider);
    
    // Filter Logic
    final jobs = transporterState.availableJobs.where((job) {
      if (_selectedDistricts.isEmpty) return true;
      final listing = job['listing'] ?? {};
      final pickup = listing['pickup_district'];
      final delivery = job['delivery_district'];
      return (pickup != null && _selectedDistricts.contains(pickup)) || 
             (delivery != null && _selectedDistricts.contains(delivery));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Jobs'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_list), onPressed: _showFilterDialog),
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.read(transporterProvider.notifier).loadAvailableJobs()),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(transporterProvider.notifier).loadAvailableJobs(),
        child: transporterState.isLoading
          ? const ListingShimmer()
          : jobs.isEmpty
              ? const EmptyStateWidget(
                  message: "No transport jobs available right now.",
                  icon: Icons.local_shipping_outlined,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: jobs.length,
                  itemBuilder: (context, index) => _JobCard(job: jobs[index], isMyDelivery: false),
                ),
      ),
    );
  }
}

// TAB 2: MY DELIVERIES
class _MyDeliveriesTab extends ConsumerStatefulWidget {
  const _MyDeliveriesTab();

  @override
  ConsumerState<_MyDeliveriesTab> createState() => _MyDeliveriesTabState();
}

class _MyDeliveriesTabState extends ConsumerState<_MyDeliveriesTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(transporterProvider.notifier).loadMyDeliveries());
  }

  @override
  Widget build(BuildContext context) {
    final transporterState = ref.watch(transporterProvider);
    final deliveries = transporterState.myDeliveries;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Deliveries'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh), 
            onPressed: () => ref.read(transporterProvider.notifier).loadMyDeliveries()
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.read(transporterProvider.notifier).loadMyDeliveries(),
        child: transporterState.isLoading
          ? const ListingShimmer()
          : deliveries.isEmpty
              ? const EmptyStateWidget(
                  message: "You have no active deliveries.",
                  icon: Icons.assignment_turned_in_outlined,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: deliveries.length,
                  itemBuilder: (context, index) => _JobCard(job: deliveries[index], isMyDelivery: true),
                ),
      ),
    );
  }
}

// TAB 3: PROFILE
class _ProfileTab extends ConsumerStatefulWidget {
  const _ProfileTab();

  @override
  ConsumerState<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<_ProfileTab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(transporterProvider.notifier).loadStats());
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final transporterState = ref.watch(transporterProvider);
    
    final vehicleType = user?.transporterDetails?['vehicle_type'] ?? 'Vehicle Not Set';
    final vehicleNumber = user?.transporterDetails?['vehicle_number'] ?? 'Number Not Set';
    
    // Handle boolean or 1/0 from backend
    bool isAvailable = false;
    if (user?.transporterDetails?['is_available'] != null) {
      final val = user?.transporterDetails?['is_available'];
      if (val is bool) isAvailable = val;
      else if (val is int) isAvailable = val == 1;
      else if (val is String) isAvailable = val == '1' || val == 'true';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Transporter Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.blue,
              backgroundImage: user?.profileImage != null
                  ? NetworkImage('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/${user!.profileImage}')
                  : null,
              child: user?.profileImage == null
                  ? const Icon(Icons.local_shipping, size: 50, color: Colors.white)
                  : null,
            ),
            const SizedBox(height: 16),
            Text(user?.name ?? 'Transporter', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                 const Icon(Icons.star, color: Colors.amber, size: 20),
                 Text(' ${transporterState.completedJobs} Jobs Completed', style: const TextStyle(fontSize: 16, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 32),
            
            // Availability Switch
            SwitchListTile(
              title: const Text('Available for Hire'),
              value: isAvailable, 
              onChanged: (val) async {
                  try {
                    await ref.read(authProvider.notifier).updateProfile({'is_available': val});
                  } catch(e) {
                     if(context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to update: $e')));
                     }
                  }
              }, 
              secondary: Icon(Icons.power_settings_new, color: isAvailable ? Colors.green : Colors.grey),
            ),
            const Divider(),

            // Vehicle Details
            ListTile(
              leading: const Icon(Icons.directions_car),
              title: const Text('Vehicle Details'),
              subtitle: Text('$vehicleType - ${vehicleNumber.toUpperCase()}'),
            ),
            const Divider(),

            // Contact Info (Phone)
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Contact Number'),
              subtitle: Text(user?.phone ?? 'Not Set'),
            ),
            const Divider(),

            // Base Location
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Base Location'),
              // Display location in Uppercase as requested
              subtitle: Text((user?.transporterDetails?['location_address'] ?? 'Not Set').toString().toUpperCase()),
            ),
            const Divider(),

            // Earnings
            Card(
              color: Colors.green[50],
              child: ListTile(
                leading: const Icon(Icons.attach_money, color: Colors.green),
                title: const Text('Total Earnings'),
                trailing: Text(
                  'LKR ${transporterState.totalEarnings.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Menu
             ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Job History'),
               onTap: () => context.push('/order-history'),
            ),
            const Divider(),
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
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/edit-profile'),
                icon: const Icon(Icons.edit),
                label: const Text('Edit Profile'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => ref.read(authProvider.notifier).logout(),
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// SHARED JOB CARD
class _JobCard extends ConsumerWidget {
  final Map<String, dynamic> job;
  final bool isMyDelivery;

  const _JobCard({required this.job, required this.isMyDelivery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listing = job['listing'] ?? {};
    final buyer = job['buyer'] ?? {};
    final buyerProfile = buyer['buyer_profile'] ?? {};
    
    final title = listing['title'] ?? 'Cargo';
    final qty = job['quantity']?.toString() ?? '0';
    final unit = listing['unit'] ?? 'kg';
    final status = job['status'] ?? 'pending';
    
    final pickupAddress = listing['pickup_location_address'] ?? 'Unknown Pickup';
    final pickupDistrict = listing['pickup_district'] ?? '';

    final deliveryAddress = job['delivery_address'] ?? buyerProfile['location_address'] ?? buyer['email'] ?? 'Contact Buyer';
    final deliveryDistrict = job['delivery_district'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title, 
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isMyDelivery)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Chip(
                      label: Text(status.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                      backgroundColor: _getStatusColor(status),
                      padding: EdgeInsets.zero,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Quantity: $qty $unit', style: const TextStyle(fontSize: 16)),
            const Divider(height: 24),
            
            // Pickup
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.store, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pickup From:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(pickupAddress, style: const TextStyle(fontWeight: FontWeight.w500)),
                      if(pickupDistrict.isNotEmpty)
                        Text(pickupDistrict, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Delivery
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Deliver To:', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      Text(deliveryAddress, style: const TextStyle(fontWeight: FontWeight.w500)),
                      if(deliveryDistrict.isNotEmpty)
                        Text(deliveryDistrict, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // ACTIONS
            SizedBox(
              width: double.infinity,
              height: 45,
              child: isMyDelivery 
                ? _buildStatusButton(ref, context, job['id'], status)
                : ElevatedButton(
                    onPressed: () async {
                      await ref.read(transporterProvider.notifier).updateJobStatus(job['id'], 'driver_assigned');
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job Accepted!')));
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[800], foregroundColor: Colors.white),
                    child: const Text('Accept Job'),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget? _buildStatusButton(WidgetRef ref, BuildContext context, int jobId, String status) {
    if (status == 'driver_assigned') {
      return ElevatedButton(
        onPressed: () => ref.read(transporterProvider.notifier).updateJobStatus(jobId, 'shipped'),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
        child: const Text('Mark as Picked Up'),
      );
    } else if (status == 'shipped') {
      return ElevatedButton(
        onPressed: () => ref.read(transporterProvider.notifier).updateJobStatus(jobId, 'delivered'),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
        child: const Text('Mark as Delivered'),
      );
    } else if (status == 'delivered') {
      return OutlinedButton(
        onPressed: null,
        child: const Text('Completed'),
      );
    }
    return null;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'driver_assigned': return Colors.blue;
      case 'shipped': return Colors.orange;
      case 'delivered': return Colors.green;
      case 'completed': return Colors.grey;
      default: return Colors.grey;
    }
  }
}
