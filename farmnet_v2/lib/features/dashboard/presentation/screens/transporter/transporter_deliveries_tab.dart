import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/features/transport/data/transport_repository.dart';

class TransporterDeliveriesTab extends ConsumerStatefulWidget {
  const TransporterDeliveriesTab({super.key});

  @override
  ConsumerState<TransporterDeliveriesTab> createState() => _TransporterDeliveriesTabState();
}

class _TransporterDeliveriesTabState extends ConsumerState<TransporterDeliveriesTab> {
  List<Map<String, dynamic>> _myDeliveries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDeliveries();
  }

  Future<void> _fetchDeliveries() async {
    setState(() => _isLoading = true);
    try {
      final mine = await ref.read(transportRepositoryProvider).getMyDeliveries();
      if(mounted) {
        setState(() {
          _myDeliveries = mine;
          _isLoading = false;
        });
      }
    } catch (e) {
      if(mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _markDelivered(int id) async {
    try {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marking as delivered...')));
       await ref.read(transportRepositoryProvider).markAsDelivered(id);
       _fetchDeliveries();
       if(mounted) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Delivery Completed!')));
       }
    } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    
    if (_myDeliveries.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No active deliveries.', style: TextStyle(color: Colors.grey, fontSize: 16)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _myDeliveries.length,
      itemBuilder: (context, index) {
        final job = _myDeliveries[index];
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
                    const Icon(Icons.local_shipping, color: Colors.orange),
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
                    onPressed: () => _markDelivered(job['id']),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Mark as Delivered'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
