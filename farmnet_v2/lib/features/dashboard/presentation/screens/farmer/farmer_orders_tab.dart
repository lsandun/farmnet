import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/features/marketplace/data/marketplace_repository.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class FarmerOrdersTab extends ConsumerStatefulWidget {
  const FarmerOrdersTab({super.key});

  @override
  ConsumerState<FarmerOrdersTab> createState() => _FarmerOrdersTabState();
}

class _FarmerOrdersTabState extends ConsumerState<FarmerOrdersTab> {
  List<Map<String, dynamic>> _orders = [];
  Map<String, dynamic> _stats = {
    'totalSales': 0.0,
    'pendingCount': 0,
    'activeCount': 0,
  };
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final repo = ref.read(marketplaceRepositoryProvider);
      
      // Fetch both in parallel
      final results = await Future.wait([
        repo.getIncomingOrders(),
        repo.getFarmerStats(),
      ]);

      if(mounted) {
        setState(() {
          _orders = results[0] as List<Map<String, dynamic>>;
          _stats = results[1] as Map<String, dynamic>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if(mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _updateStatus(int id, String status) async {
    try {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updating...')));
       await ref.read(marketplaceRepositoryProvider).updateOrderStatus(id, status);
       _fetchData(); // Refresh list and stats
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted': return Colors.green;
      case 'rejected': return Colors.red;
      case 'completed': return Colors.blue;
      case 'cancelled': return Colors.grey;
      case 'in_transit': return Colors.orange;
      case 'delivered': return Colors.teal;
      default: return Colors.orange;
    }
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon, {bool isLarge = false}) {
    return Container(
      width: isLarge ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
              Icon(icon, color: Colors.white54, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  String _getLocalizedStatus(BuildContext context, String status) {
    final loc = AppLocalizations.of(context)!;
    switch (status.toLowerCase()) {
      case 'pending': return loc.statusPending;
      case 'accepted': return loc.statusAccepted;
      case 'rejected': return loc.statusRejected;
      case 'completed': return loc.statusCompleted;
      case 'in_transit': return loc.statusInTransit;
      case 'delivered': return loc.statusDelivered;
      default: return status.toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // --- STATS OVERVIEW ---
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey.withOpacity(0.05),
          child: Column(
            children: [
              _buildStatCard(
                AppLocalizations.of(context)!.totalSales, 
                '${AppLocalizations.of(context)!.currencyRs} ${_stats['totalSales'].toStringAsFixed(2)}', 
                Colors.green.shade700, 
                Icons.account_balance_wallet,
                isLarge: true
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      AppLocalizations.of(context)!.pending, 
                      '${_stats['pendingCount']}', 
                      Colors.orange, 
                      Icons.hourglass_empty
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatCard(
                      AppLocalizations.of(context)!.active, 
                      '${_stats['activeCount']}', 
                      Colors.blue, 
                      Icons.local_shipping
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        const Divider(height: 1),

        // --- ORDERS LIST ---
        Expanded(
          child: _orders.isEmpty 
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inbox, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context)!.noOrdersYet, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _orders.length,
              itemBuilder: (context, index) {
                final order = _orders[index];
                final listing = order['listings'] ?? {};
                final buyer = order['profiles'] ?? {};
                final address = order['user_addresses'] ?? {};
                final status = order['status'] ?? 'pending';
                final qty = order['quantity_kg'];
                final total = order['total_price'];
                
                return Card(
                  elevation: 3,
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header: Item & Status
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                '${listing['title'] ?? 'Unknown Item'} - $qty kg',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(status).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: _getStatusColor(status)),
                              ),
                              child: Text(
                                _getLocalizedStatus(context, status), // Localized Status
                                style: TextStyle(
                                    color: _getStatusColor(status), fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        
                        // Buyer Info
                        Row(
                          children: [
                            const Icon(Icons.person, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(buyer['full_name'] ?? 'Unknown Buyer', style: const TextStyle(fontWeight: FontWeight.w500)),
                          ],
                        ),
                        const SizedBox(height: 4),
                         Row(
                          children: [
                            const Icon(Icons.location_on, size: 16, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${address['label'] ?? 'Address'} - ${address['city'] ?? ''}, ${address['district'] ?? ''}',
                                style: const TextStyle(color: Colors.grey),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        // Price
                        Text(
                          '${AppLocalizations.of(context)!.labelTotal}: ${AppLocalizations.of(context)!.currencyRs} $total',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                        
                        // Actions (Only for pending)
                        if (status == 'pending')
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => _updateStatus(order['id'], 'rejected'),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: Colors.red,
                                      side: const BorderSide(color: Colors.red),
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => _updateStatus(order['id'], 'accepted'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Accept'),
                                  ),
                                ),
                              ],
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
