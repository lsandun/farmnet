import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/order_history_provider.dart';
import '../../constants/app_urls.dart';
import 'package:intl/intl.dart';

class OrderHistoryScreen extends ConsumerWidget {
  final String? filter; // 'pending', 'completed', 'active'
  const OrderHistoryScreen({super.key, this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(orderHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(filter != null ? '${filter![0].toUpperCase()}${filter!.substring(1)} Orders' : 'Order History')),
      body: historyAsync.when(
        data: (allOrders) {
          // Filtering logic
          List<dynamic> orders = allOrders;
          if (filter != null) {
            final f = filter!.toLowerCase();
            if (f == 'completed') {
              orders = allOrders.where((o) => ['completed', 'delivered', 'rejected', 'cancelled'].contains(o['status'])).toList();
            } else if (f == 'pending') {
              orders = allOrders.where((o) => o['status'] == 'pending').toList();
            } else if (f == 'active') {
              // Active = In Progress
              orders = allOrders.where((o) => ['confirmed', 'processing', 'ready_for_pickup', 'driver_assigned', 'picked_up'].contains(o['status'])).toList();
            }
          }

          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Icon(Icons.history, size: 80, color: Colors.grey),
                   const SizedBox(height: 16),
                   Text('No ${filter ?? ""} orders found.', style: const TextStyle(color: Colors.grey)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _OrderHistoryCard(order: order);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}

class _OrderHistoryCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const _OrderHistoryCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final listing = order['listing'] ?? {};
    final title = listing['title'] ?? 'Unknown Item';
    final quantity = double.tryParse(order['quantity']?.toString() ?? '0') ?? 0.0;
    final total = double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0.0;
    final unit = listing['unit'] ?? 'kg';
    final status = order['status'] ?? 'unknown';
    final dateStr = order['created_at'];
    final date = dateStr != null ? DateTime.parse(dateStr) : DateTime.now();
    final formattedDate = DateFormat('MMM dd, yyyy').format(date);
    
    final currencyFormatter = NumberFormat.currency(symbol: 'LKR ', decimalDigits: 2, customPattern: 'LKR #,##0.00');

    // Image logic
    String? imageUrl;
    if (listing['images'] != null && (listing['images'] as List).isNotEmpty) {
       final firstImage = listing['images'][0];
       if (firstImage is String) imageUrl = firstImage;
       else if (firstImage is Map) imageUrl = firstImage['image_path'] ?? firstImage['url'];
    } else {
      imageUrl = listing['image_url'];
    }
    if (imageUrl != null && !imageUrl.startsWith('http')) {
       imageUrl = '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl';
    }


    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/order-details', extra: order),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(12),
                  image: imageUrl != null 
                       ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover)
                       : null,
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: imageUrl == null ? const Icon(Icons.image, color: Colors.grey, size: 30) : null,
              ),
              const SizedBox(width: 12),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      title, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.2),
                      maxLines: 2, 
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    
                    // Details
                    Text('$quantity $unit  •  ${currencyFormatter.format(total)}', 
                         style: TextStyle(color: Colors.grey[800], fontSize: 14, fontWeight: FontWeight.w500)
                    ),
                    const SizedBox(height: 8),

                    // Status and Date
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(child: _buildStatusChip(status)),
                        const SizedBox(width: 8),
                        Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'completed':
      case 'delivered':
        color = Colors.green;
        break;
      case 'cancelled':
      case 'rejected':
        color = Colors.red;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      default:
        color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
    );
  }
}
