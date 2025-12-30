import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/features/transport/data/transport_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransporterJobsTab extends ConsumerStatefulWidget {
  const TransporterJobsTab({super.key});

  @override
  ConsumerState<TransporterJobsTab> createState() => _TransporterJobsTabState();
}

class _TransporterJobsTabState extends ConsumerState<TransporterJobsTab> {
  List<Map<String, dynamic>> _availableJobs = [];
  bool _isLoading = true;
  List<String> _preferredDistricts = []; // Loaded from profile
  List<String> _selectedFilterDistricts = []; // For local filtering

  // Sri Lanka Districts
  final List<String> _allDistricts = [
    'Ampara', 'Anuradhapura', 'Badulla', 'Batticaloa', 'Colombo', 'Galle', 'Gampaha', 
    'Hambantota', 'Jaffna', 'Kalutara', 'Kandy', 'Kegalle', 'Kilinochchi', 'Kurunegala', 
    'Mannar', 'Matale', 'Matara', 'Monaragala', 'Mullaitivu', 'Nuwara Eliya', 'Polonnaruwa', 
    'Puttalam', 'Ratnapura', 'Trincomalee', 'Vavuniya'
  ];

  late RealtimeChannel _orderSubscription;

  @override
  void initState() {
    super.initState();
    _initData();
    _setupRealtimeSubscription();
  }

  Future<void> _initData() async {
    setState(() => _isLoading = true);
    
    // 1. Fetch Profile for defaults
    final profile = await ref.read(transportRepositoryProvider).getTransporterProfile();
    if(profile != null && profile['preferred_districts'] != null) {
      _preferredDistricts = List<String>.from(profile['preferred_districts']);
      _selectedFilterDistricts = List<String>.from(_preferredDistricts);
    }
    
    // 2. Fetch Jobs
    await _fetchJobs();
  }

  Future<void> _fetchJobs() async {
    try {
      final available = await ref.read(transportRepositoryProvider).getAvailableJobs(
        filterDistricts: _selectedFilterDistricts.isEmpty ? null : _selectedFilterDistricts
      );
      if(mounted) {
        setState(() {
          _availableJobs = available;
          _isLoading = false;
        });
      }
    } catch (e) {
      if(mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _setupRealtimeSubscription() {
    _orderSubscription = Supabase.instance.client
        .channel('public:orders')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'status',
            value: 'accepted',
          ),
          callback: (payload, [ref]) {
             // New accepted order!
             // Check if it matches our preference (Needs details that might not be in payload, payload is raw row)
             // Payload only has new row. Join info is missing.
             // We can check if we should refresh.
             
             // Simple Logic: Refresh list.
             _fetchJobs();
             
             // Show notification if it's an INSERT or UPDATE to accepted
             if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('New Job Available! 🚛'),
                    action: SnackBarAction(label: 'Refresh', onPressed: _fetchJobs),
                  ),
                );
             }
          },
        )
        .subscribe();
  }

  Future<void> _showFilterDialog() async {
    // Temp selection
    final List<String> tempSelected = List.from(_selectedFilterDistricts);

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Filter by District'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  children: _allDistricts.map((district) {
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
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), // Cancel
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Update State
                    this.setState(() {
                      _selectedFilterDistricts = tempSelected;
                      _preferredDistricts = tempSelected; // Also update preference
                    });
                    
                    Navigator.pop(context);
                    
                    // Save to Profile (Fire & Forget)
                    ref.read(transportRepositoryProvider).updateTransporterProfile(
                      preferredDistricts: tempSelected
                    );
                    
                    // Refresh Jobs
                    _fetchJobs();
                  },
                  child: const Text('Apply & Save'),
                ),
              ],
            );
          },
        );
      },
    );
    
  }

  Future<void> _acceptJob(int id) async {
    try {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Accepting Job...')));
       await ref.read(transportRepositoryProvider).acceptJob(id);
       _fetchJobs(); 
       if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job Accepted! Check "My Deliveries" tab.')));
       }
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  void dispose() {
    _orderSubscription.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    
    return Column(
      children: [
        // Filter Header
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedFilterDistricts.isEmpty 
                  ? 'All Districts' 
                  : '${_selectedFilterDistricts.length} Districts Selected',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(
                  _selectedFilterDistricts.isEmpty ? Icons.filter_alt_off : Icons.filter_alt,
                  color: Colors.blue,
                ),
                onPressed: _showFilterDialog,
                tooltip: 'Filter Districts',
              ),
            ],
          ),
        ),
        
        // List
        Expanded(
          child: _availableJobs.isEmpty 
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('No available jobs in selected districts.'),
                    Text('Try changing your filters.', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _availableJobs.length,
                itemBuilder: (context, index) {
                  final job = _availableJobs[index];
                  final listing = job['listings'] ?? {};
                  final address = job['user_addresses'] ?? {};
                  final qty = job['quantity_kg'];
                  
                  final route = 'Farmer Location ➔ ${address['city'] ?? 'Buyer Location'}';
                  final earnings = 'Rs. ${(qty * 15).toStringAsFixed(0)}';
                  
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.red, size: 16),
                              const SizedBox(width: 4),
                              Text(address['district'] ?? 'Unknown District', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.local_shipping, color: Colors.blue),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  route,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Goods: ${listing['title'] ?? 'Unknown'} - $qty kg'),
                          const SizedBox(height: 4),
                          Text('Estimated Earnings: $earnings', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                          
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _acceptJob(job['id']),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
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
              ),
        ),
      ],
    );
  }
}
