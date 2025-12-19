import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../constants/app_urls.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../features/buyer/presentation/widgets/rate_order_dialog.dart';
import '../../../features/buyer/presentation/screens/buyer_dashboard.dart'; // For refreshing provider

class OrderDetailsScreen extends ConsumerWidget {
  final Map<String, dynamic> order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listing = order['listing'] ?? {};
    final buyer = order['buyer'] ?? {};
    final farmer = order['farmer'] ?? {};
    
    final title = listing['title'] ?? 'Unknown Item';
    final qty = double.tryParse(order['quantity']?.toString() ?? '0') ?? 0.0;
    final total = double.tryParse(order['total_amount']?.toString() ?? '0') ?? 0.0;
    final unit = listing['unit'] ?? 'kg';
    final status = order['status']?.toString().toUpperCase() ?? 'UNKNOWN';
    final dateStr = order['created_at'];
    final date = dateStr != null ? DateTime.parse(dateStr) : DateTime.now();
    final formattedDate = DateFormat('MMMM dd, yyyy – hh:mm a').format(date);
    final orderId = order['order_number'] ?? 'ID#${order['id']}';
    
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

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status and ID
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(orderId, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                Chip(
                  label: Text(status, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  backgroundColor: _getStatusColor(status),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Placed on $formattedDate', style: const TextStyle(color: Colors.grey, fontSize: 13)),
            const SizedBox(height: 24),

            // Product Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: imageUrl != null 
                             ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover)
                             : null,
                        color: Colors.grey[200],
                      ),
                      child: imageUrl == null ? const Icon(Icons.image, color: Colors.grey) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                          const SizedBox(height: 4),
                          Text('Sold by ${farmer['name'] ?? "Farmer"}', style: const TextStyle(color: Colors.grey)),
                          const SizedBox(height: 8),
                           Text(currencyFormatter.format(total / (qty == 0 ? 1 : qty)) + ' / $unit', style: const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payment Summary
            const Text('Payment Summary', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50], 
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!)
              ),
              child: Column(
                children: [
                  _buildSummaryRow('Quantity', '$qty $unit'),
                  const SizedBox(height: 8),
                  _buildSummaryRow('Subtotal', currencyFormatter.format(total)),
                  const Divider(height: 24),
                  _buildSummaryRow('Total Amount', currencyFormatter.format(total), isBold: true, color: Colors.green[800]),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Delivery Info
            const Text('Delivery Information', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Container(
               padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50], 
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!)
              ),
              child: Column(
                children: [
                   Row(
                     children: [
                       const Icon(Icons.location_on, color: Colors.red),
                       const SizedBox(width: 12),
                       Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             const Text('Delivery Address', style: TextStyle(color: Colors.grey, fontSize: 12)),
                             Text(order['delivery_address'] ?? 'No address provided', style: const TextStyle(fontWeight: FontWeight.w500)),
                             if (order['delivery_district'] != null)
                               Text(order['delivery_district'], style: const TextStyle(color: Colors.grey)),
                           ],
                         ),
                       ),
                     ],
                   ),
                   const SizedBox(height: 16),
                   Row(
                     children: [
                       const Icon(Icons.person, color: Colors.blue),
                       const SizedBox(width: 12),
                       Expanded(
                         child: Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             const Text('Contact Buyer', style: TextStyle(color: Colors.grey, fontSize: 12)),
                             Text(buyer['name'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.w500)),
                             Text(buyer['phone'] ?? buyer['email'] ?? 'No contact info', style: const TextStyle(color: Colors.grey)),
                           ],
                         ),
                       ),
                     ],
                   ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to History'),
              ),
            ),
            const SizedBox(height: 20),
            
            // Rate Button for Buyer
            if (ref.watch(authProvider).user?.role == 'buyer' && 
                (status == 'DELIVERED' || status == 'COMPLETED') && 
                order['is_reviewed'] != true)
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context, 
                        builder: (context) => RateOrderDialog(
                          orderId: order['id'], 
                          onSuccess: () {
                             // Refresh orders logic if needed
                             // Since we are in core package, we can't easily refresh specific buyer provider without dependency.
                             // But we imported it.
                             ref.invalidate(buyerOrdersProvider); 
                          }
                        )
                      );
                    },
                    icon: const Icon(Icons.star),
                    label: const Text('Rate Farmer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber, 
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false, Color? color}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
        Text(value, style: TextStyle(
          fontSize: isBold ? 16 : 14, 
          fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          color: color ?? Colors.black,
        )),
      ],
    );
  }

  Color _getStatusColor(String status) {
    status = status.toLowerCase();
    if(status == 'delivered' || status == 'completed') return Colors.green;
    if(status == 'cancelled' || status == 'rejected') return Colors.red;
    if(status == 'pending') return Colors.orange;
    if(status == 'ready_for_pickup') return Colors.blue;
    return Colors.grey;
  }
}
