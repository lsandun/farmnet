import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/features/marketplace/data/marketplace_repository.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BuyerOrdersTab extends ConsumerStatefulWidget {
  const BuyerOrdersTab({super.key});

  @override
  ConsumerState<BuyerOrdersTab> createState() => _BuyerOrdersTabState();
}

class _BuyerOrdersTabState extends ConsumerState<BuyerOrdersTab> {
  List<Map<String, dynamic>> _allOrders = [];
  bool _isLoading = true;
  
  // Filters
  String _searchQuery = '';
  String _selectedStatus = 'All';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    try {
      final orders = await ref.read(marketplaceRepositoryProvider).getMyOrders();
      if (mounted) {
        setState(() {
          _allOrders = orders;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _cancelOrder(int orderId) async {
    final loc = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(loc.dialogCancelTitle),
        content: Text(loc.dialogCancelContent),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(loc.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true), 
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(loc.btnCancelOrder),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        // Direct Supabase call for cancellation as no repo method exists for this specific action yet,
        // or we could add it to repo. For now doing direct call or adding to repo is better. 
        // User asked to implement Logic: "call Supabase: await supabase.from('orders').update..."
        await Supabase.instance.client
            .from('orders')
            .update({'status': 'cancelled'})
            .eq('id', orderId);
            
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(loc.msgOrderCancelled)));
           _fetchOrders();
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  List<Map<String, dynamic>> _getFilteredOrders() {
    return _allOrders.where((order) {
      final listing = order['listings'] ?? {};
      final title = (listing['title'] ?? '').toString().toLowerCase();
      final status = (order['status'] ?? '').toString().toLowerCase();
      final date = DateTime.parse(order['created_at']);

      // 1. Search
      if (_searchQuery.isNotEmpty && !title.contains(_searchQuery.toLowerCase())) {
        return false;
      }

      // 2. Status Filter
      if (_selectedStatus != 'All' && status != _selectedStatus.toLowerCase()) {
        return false;
      }

      // 3. Date Filter
      if (_selectedDate != null) {
        final isSameDay = date.year == _selectedDate!.year && 
                          date.month == _selectedDate!.month && 
                          date.day == _selectedDate!.day;
        if (!isSameDay) return false;
      }

      return true;
    }).toList();
  }

  Map<String, List<Map<String, dynamic>>> _groupOrdersByDate(List<Map<String, dynamic>> orders) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var order in orders) {
      final dateStr = DateTime.parse(order['created_at']).toLocal().toString().split(' ')[0];
      if (!grouped.containsKey(dateStr)) {
        grouped[dateStr] = [];
      }
      grouped[dateStr]!.add(order);
    }
    return grouped;
  }

  String _getLocalizedDateHeader(BuildContext context, String dateStr) {
    final date = DateTime.parse(dateStr);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) return AppLocalizations.of(context)!.headerToday;
    if (checkDate == yesterday) return AppLocalizations.of(context)!.headerYesterday;
    return dateStr;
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
      case 'cancelled': return loc.statusCancelledByBuyer;
      default: return status.toUpperCase();
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'accepted': return Colors.green;
      case 'rejected': return Colors.red;
      case 'completed': return Colors.blue;
      case 'in_transit': return Colors.orange;
      case 'delivered': return Colors.teal;
      case 'cancelled': return Colors.red.shade900;
      case 'pending':
      default: return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    final filteredOrders = _getFilteredOrders();
    final groupedOrders = _groupOrdersByDate(filteredOrders);
    final sortedDates = groupedOrders.keys.toList()..sort((a, b) => b.compareTo(a)); // Newest dates first

    return Column(
      children: [
        // --- SEARCH & FILTERS ---
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.searchOrdersHint,
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onChanged: (val) => setState(() => _searchQuery = val),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.calendar_today, color: _selectedDate != null ? Colors.green : Colors.grey),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) setState(() => _selectedDate = picked);
                      },
                    ),
                    if (_selectedDate != null)
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => setState(() => _selectedDate = null),
                      ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: AppLocalizations.of(context)!.filterAll,
                      isSelected: _selectedStatus == 'All',
                      onSelected: () => setState(() => _selectedStatus = 'All'),
                    ),
                    _FilterChip(
                      label: AppLocalizations.of(context)!.statusPending,
                      isSelected: _selectedStatus == 'pending',
                      onSelected: () => setState(() => _selectedStatus = 'pending'),
                    ),
                     _FilterChip(
                      label: AppLocalizations.of(context)!.statusAccepted,
                      isSelected: _selectedStatus == 'accepted',
                      onSelected: () => setState(() => _selectedStatus = 'accepted'),
                    ),
                    _FilterChip(
                      label: AppLocalizations.of(context)!.statusCompleted,
                      isSelected: _selectedStatus == 'completed',
                      onSelected: () => setState(() => _selectedStatus = 'completed'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // --- ORDER LIST ---
        Expanded(
          child: filteredOrders.isEmpty
              ? Center(child: Text(AppLocalizations.of(context)!.noOrdersYet))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sortedDates.length,
                  itemBuilder: (context, dateIndex) {
                    final dateKey = sortedDates[dateIndex];
                    final dateOrders = groupedOrders[dateKey]!;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Text(
                            _getLocalizedDateHeader(context, dateKey),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey),
                          ),
                        ),
                        ...dateOrders.map((order) {
                          final listing = order['listings'] ?? {};
                          final farmer = order['profiles'] ?? {};
                          final status = order['status'] ?? 'pending';
                          final total = order['total_price'];
                          final qty = order['quantity_kg'];

                          return Card(
                            elevation: 2,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${listing['title'] ?? 'Unknown'} ($qty kg)',
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(status).withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: _getStatusColor(status)),
                                        ),
                                        child: Text(
                                          _getLocalizedStatus(context, status),
                                          style: TextStyle(color: _getStatusColor(status), fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text('${farmer['full_name'] ?? 'Unknown Farmer'}', style: const TextStyle(color: Colors.grey)),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${AppLocalizations.of(context)!.labelTotal}: ${AppLocalizations.of(context)!.currencyRs} $total',
                                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                      ),
                                      if (status == 'pending')
                                        SizedBox(
                                          height: 32,
                                          child: OutlinedButton(
                                            onPressed: () => _cancelOrder(order['id']),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: Colors.red,
                                              side: const BorderSide(color: Colors.red),
                                              padding: const EdgeInsets.symmetric(horizontal: 12),
                                            ),
                                            child: Text(AppLocalizations.of(context)!.btnCancelOrder),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _FilterChip({required this.label, required this.isSelected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        selectedColor: Colors.green.shade100,
        checkmarkColor: Colors.green,
        labelStyle: TextStyle(color: isSelected ? Colors.green.shade900 : Colors.black),
      ),
    );
  }
}
