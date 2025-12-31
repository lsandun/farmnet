import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/features/transport/data/transport_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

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

  // Stats for Dashboard
  Map<String, dynamic> _stats = {'earnings': 0.0, 'completed': 0, 'active': 0};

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

    // 4. Fetch Dashboard Stats (Earnings)
    final dbStats = await ref.read(transportRepositoryProvider).getDashboardStats();

    if(mounted) {
      setState(() {
        _availableJobs = available;
        _currentLoad = (stats['currentLoad'] as num).toDouble();
        _maxCapacity = (stats['maxCapacity'] as num).toDouble();
        _vehicleName = stats['vehicleName'] ?? 'Unknown';
        _vehicleType = stats['vehicleType'] ?? {};
        _stats = dbStats;
        _isLoading = false;
      });
    }
  }

  // ... (realtime setup remains same)

  Widget _buildDashboardOverview() {
    final earnings = (_stats['earnings'] as num?)?.toDouble() ?? 0.0;
    final completed = _stats['completed'] ?? 0;
    final active = _stats['active'] ?? 0;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.indigo.shade900, Colors.indigo.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppLocalizations.of(context)!.earnings, style: const TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 4),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.account_balance_wallet, color: Colors.white),
              )
            ],
          ),
           Text(
            'Rs. ${earnings.toStringAsFixed(0)}',
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           Text('$completed', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                           Text(AppLocalizations.of(context)!.completed, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_shipping, color: Colors.orangeAccent, size: 20),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           Text('$active', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                           Text(AppLocalizations.of(context)!.active, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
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

  String _getLocalizedDistrict(BuildContext context, String districtName) {
    final loc = AppLocalizations.of(context)!;
    switch (districtName.toLowerCase().replaceAll(' ', '')) {
      case 'ampara': return loc.distAmpara;
      case 'anuradhapura': return loc.distAnuradhapura;
      case 'badulla': return loc.distBadulla;
      case 'batticaloa': return loc.distBatticaloa;
      case 'colombo': return loc.distColombo;
      case 'galle': return loc.distGalle;
      case 'gampaha': return loc.distGampaha;
      case 'hambantota': return loc.distHambantota;
      case 'jaffna': return loc.distJaffna;
      case 'kalutara': return loc.distKalutara;
      case 'kandy': return loc.distKandy;
      case 'kegalle': return loc.distKegalle;
      case 'kilinochchi': return loc.distKilinochchi;
      case 'kurunegala': return loc.distKurunegala;
      case 'mannar': return loc.distMannar;
      case 'matale': return loc.distMatale;
      case 'matara': return loc.distMatara;
      case 'monaragala': return loc.distMonaragala;
      case 'mullaitivu': return loc.distMullaitivu;
      case 'nuwaraeliya': return loc.distNuwaraEliya;
      case 'polonnaruwa': return loc.distPolonnaruwa;
      case 'puttalam': return loc.distPuttalam;
      case 'ratnapura': return loc.distRatnapura;
      case 'trincomalee': return loc.distTrincomalee;
      case 'vavuniya': return loc.distVavuniya;
      default: return districtName;
    }
  }

  String _getLocalizedVehicle(BuildContext context, String vehicleType) {
    final loc = AppLocalizations.of(context)!;
    switch (vehicleType.toLowerCase().replaceAll(' ', '')) {
      case 'threewheeler': return loc.vehThreeWheeler;
      case 'lorry': return loc.vehLorry;
      case 'van': return loc.vehVan;
      case 'truck': return loc.vehTruck;
      case 'motorbike':
      case 'bike': return loc.vehBike;
      default: return vehicleType;
    }
  }

  Future<void> _showFilterDialog() async {
    final List<String> tempSelected = List.from(_selectedFilterDistricts);
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(AppLocalizations.of(context)!.filterByDistrict),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  children: _allDistricts.map((district) {
                    return CheckboxListTile(
                      title: Text(_getLocalizedDistrict(context, district)),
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
                  child: Text(AppLocalizations.of(context)!.cancel),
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
                  child: Text(AppLocalizations.of(context)!.btnApplySave),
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
        // 1. Dashboard Overview (New Section)
        _buildDashboardOverview(),

        // 2. Load Meter Section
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
                       Text(_vehicleName.isEmpty ? '' : '${_getLocalizedVehicle(context, _vehicleName)} ${AppLocalizations.of(context)!.vehicleDetails}', style: const TextStyle(fontWeight: FontWeight.bold)),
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
                _selectedFilterDistricts.isEmpty ? AppLocalizations.of(context)!.labelAllDistricts : '${_selectedFilterDistricts.length} ${AppLocalizations.of(context)!.districtsSelected}',
                style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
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
                  
                  final route = '${AppLocalizations.of(context)!.locationFrom}: Farmer Location ➔ ${AppLocalizations.of(context)!.locationTo}: ${address['city'] ?? 'Buyer Location'}';
                  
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
                             Text('${AppLocalizations.of(context)!.earnings}: Rs. ${fee.toStringAsFixed(0)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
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
                                _vehicleType.isEmpty ? 'Update Profile First' : (hasSpace ? AppLocalizations.of(context)!.btnAcceptJob : 'Not Enough Space!'),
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
