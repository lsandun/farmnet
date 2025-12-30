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
  // Data
  List<Map<String, dynamic>> _availableJobs = [];
  bool _isLoading = true;
  List<String> _preferredDistricts = []; 
  List<String> _selectedFilterDistricts = []; 
  
  // Stats for Load Meter
  double _currentLoad = 0.0;
  double _maxCapacity = 0.0;
  String _vehicleName = 'Unknown';
  Map<String, dynamic> _vehicleType = {};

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
    await _refreshAll();
  }

  Future<void> _refreshAll() async {
    // 1. Fetch Profile/Filters
    final profile = await ref.read(transportRepositoryProvider).getTransporterProfile();
    if(profile != null && profile['preferred_districts'] != null) {
      if(_preferredDistricts.isEmpty) { // Only set initial defaults from profile
        _preferredDistricts = List<String>.from(profile['preferred_districts']);
        _selectedFilterDistricts = List<String>.from(_preferredDistricts);
      }
    }
    
    // 2. Fetch Jobs
    final available = await ref.read(transportRepositoryProvider).getAvailableJobs(
      filterDistricts: _selectedFilterDistricts.isEmpty ? null : _selectedFilterDistricts
    );

    // 3. Fetch Loading Stats
    final stats = await ref.read(transportRepositoryProvider).getTransporterStats();

    if(mounted) {
      setState(() {
        _availableJobs = available;
        _currentLoad = (stats['currentLoad'] as num).toDouble();
        _maxCapacity = (stats['maxCapacity'] as num).toDouble();
        _vehicleName = stats['vehicleName'] ?? 'Unknown';
        _vehicleType = stats['vehicleType'] ?? {};
        _isLoading = false;
      });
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
             _refreshAll();
             if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('New Job Available! 🚛'),
                    action: SnackBarAction(label: 'Refresh', onPressed: _refreshAll),
                  ),
                );
             }
          },
        )
        .subscribe();
  }

  Future<void> _showFilterDialog() async {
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
                  onPressed: () => Navigator.pop(context), 
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    this.setState(() {
                      _selectedFilterDistricts = tempSelected;
                    });
                    Navigator.pop(context);
                    ref.read(transportRepositoryProvider).updateTransporterProfile(
                      preferredDistricts: tempSelected
                    );
                    _refreshAll();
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

  Future<void> _acceptJob(int id, double fee) async {
    try {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Accepting Job...')));
       await ref.read(transportRepositoryProvider).acceptJob(id, fee);
       _refreshAll(); // Refresh to update load meter and remove job
       if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Job Accepted! Check "My Deliveries".')));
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
    
    // Calculate progress for meter
    final double loadProgress = (_maxCapacity > 0) ? (_currentLoad / _maxCapacity) : 0.0;
    final Color progressColor = loadProgress > 0.8 ? Colors.red : (loadProgress > 0.5 ? Colors.orange : Colors.green);

    return Column(
      children: [
        // Load Meter Section
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.blueGrey.shade50,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Row(
                     children: [
                       Icon(Icons.directions_car, color: Colors.blueGrey.shade700),
                       const SizedBox(width: 8),
                       Text('$_vehicleName Load', style: const TextStyle(fontWeight: FontWeight.bold)),
                     ],
                   ),
                   Text('${_currentLoad}kg / ${_maxCapacity}kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: loadProgress.clamp(0.0, 1.0),
                backgroundColor: Colors.grey.shade300,
                color: progressColor,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
              ),
            ],
          ),
        ),

        // Filter Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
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
                    Text('No available jobs.'),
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
                  final qty = (job['quantity_kg'] as num?)?.toDouble() ?? 0.0;
                  
                  final route = 'Farmer Location ➔ ${address['city'] ?? 'Buyer Location'}';
                  
                  // Calculate Dynamic Fee
                  double fee = 0.0;
                  if (_vehicleType.isNotEmpty) {
                     fee = ref.read(transportRepositoryProvider).calculateFee(qty, _vehicleType);
                  }
                  
                  // Validation
                  final bool hasSpace = (_currentLoad + qty) <= _maxCapacity;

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
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                                child: Text('Weight: ${qty}kg', style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                              ),
                              const Spacer(),
                              Text(address['district'] ?? 'Unknown District', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.blue, size: 16),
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
                          Text('Goods: ${listing['title'] ?? 'Unknown'}'),
                          const SizedBox(height: 4),
                          
                          // Dynamic Fee Display
                          if (_vehicleType.isNotEmpty)
                             Text('Est. Earning: Rs. ${fee.toStringAsFixed(0)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
                          else
                             const Text('Set up Profile to see Earnings', style: TextStyle(color: Colors.orange, fontStyle: FontStyle.italic)),

                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: hasSpace && _vehicleType.isNotEmpty
                                  ? () => _acceptJob(job['id'], fee)
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              child: Text(
                                _vehicleType.isEmpty ? 'Update Profile First' : (hasSpace ? 'Accept Job' : 'Not Enough Space!'),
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
      ],
    );
  }
}
