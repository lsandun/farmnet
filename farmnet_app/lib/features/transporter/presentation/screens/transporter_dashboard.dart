import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/transporter_repository.dart';
import '../../../../core/constants/districts.dart'; // Import Districts

final transporterJobsProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final repository = ref.read(transporterRepositoryProvider);
  return await repository.getAvailableJobs();
});

class TransporterDashboard extends ConsumerStatefulWidget {
  const TransporterDashboard({super.key});

  @override
  ConsumerState<TransporterDashboard> createState() => _TransporterDashboardState();
}

class _TransporterDashboardState extends ConsumerState<TransporterDashboard> {
  List<String> _selectedDistricts = []; // State for selected filters

  void _showFilterDialog() {
    // Temporary list for the dialog state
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
                          if (value == true) {
                            tempSelected.add(district);
                          } else {
                            tempSelected.remove(district);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      tempSelected.clear(); // Clear all
                    });
                  },
                  child: const Text('Clear All'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Update the main state
                    this.setState(() {
                      _selectedDistricts = List.from(tempSelected);
                    });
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
    final jobsAsync = ref.watch(transporterJobsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Jobs'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(transporterJobsProvider),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: jobsAsync.when(
        data: (allJobs) {
          // Filter Logic
          final jobs = allJobs.where((job) {
            if (_selectedDistricts.isEmpty) return true; // Show all if no filter

            final listing = job['listing'] ?? {};
            final pickupDistrict = listing['pickup_district'];
            final deliveryDistrict = job['delivery_district'];

            // Check if either pickup or delivery district is in the selected list
            bool matchPickup = pickupDistrict != null && _selectedDistricts.contains(pickupDistrict);
            bool matchDelivery = deliveryDistrict != null && _selectedDistricts.contains(deliveryDistrict);

            return matchPickup || matchDelivery;
          }).toList();

          return jobs.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_shipping_outlined, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      _selectedDistricts.isEmpty 
                        ? 'No jobs available right now.'
                        : 'No jobs found for selected districts.',
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: jobs.length,
                itemBuilder: (context, index) {
                  final job = jobs[index];
                  final listing = job['listing'] ?? {};
                  final buyer = job['buyer'] ?? {};
                  final buyerProfile = buyer['buyer_profile'] ?? {};
                  
                  final title = listing['title'] ?? 'Cargo';
                  final qty = job['quantity']?.toString() ?? '0';
                  final unit = listing['unit'] ?? 'kg';
                  
                  final pickupAddress = listing['pickup_location_address'] ?? 'Unknown Pickup';
                  final pickupDistrict = listing['pickup_district'] ?? '';

                  final deliveryAddress = job['delivery_address'] ?? buyerProfile['location_address'] ?? buyer['email'] ?? 'Contact Buyer';
                  final deliveryDistrict = job['delivery_district'] ?? '';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text('Quantity: $qty $unit', style: const TextStyle(fontSize: 16)),
                          const Divider(height: 24),
                          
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
                          SizedBox(
                            width: double.infinity,
                            height: 45,
                            child: ElevatedButton(
                              onPressed: () async {
                                try {
                                  await ref.read(transporterRepositoryProvider).acceptJob(job['id']);
                                  if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Job Accepted!'), backgroundColor: Colors.green),
                                      );
                                      ref.refresh(transporterJobsProvider);
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Failed to accept job'), backgroundColor: Colors.red),
                                      );
                                  }
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.blue[800],
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Accept Job'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
