import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_urls.dart';
import '../../data/farmer_repository.dart';
import '../providers/farmer_provider.dart';

class FarmerOrderDetailScreen extends ConsumerWidget {
  final Map<String, dynamic> order;

  const FarmerOrderDetailScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listing = order['listing'] ?? {};
    final buyer = order['buyer'] ?? {};
    
    final listingName = listing['title'] ?? 'Unknown Item';
    final quantity = order['quantity']?.toString() ?? '0';
    final unit = listing['unit'] ?? 'kg';
    final status = order['status'] ?? 'pending';
    final buyerName = buyer['name'] ?? 'Unknown Buyer';
    final totalAmount = order['total_amount']?.toString() ?? '0.00';
    final currency = listing['currency'] ?? 'LKR';
    final date = DateTime.tryParse(order['created_at'] ?? '');
    final formattedDate = date != null ? DateFormat('MMM dd, yyyy • h:mm a').format(date) : '';

    String? imageUrl;
    if (listing['images'] != null && (listing['images'] as List).isNotEmpty) {
      final firstImage = listing['images'][0];
      if (firstImage is String) imageUrl = firstImage;
      else if (firstImage is Map) imageUrl = firstImage['image_path'] ?? firstImage['url'];
    }

    Color statusColor;
    if (status == 'pending') statusColor = Colors.orange;
    else if (status == 'completed' || status == 'delivered') statusColor = Colors.green;
    else if (status == 'cancelled') statusColor = Colors.red;
    else statusColor = Colors.blue;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: statusColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: statusColor),
                  const SizedBox(width: 12),
                  Text(
                    'Status: ${status.toUpperCase()}',
                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Product Details Card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 80, height: 80,
                            color: Colors.grey[200],
                            child: imageUrl != null 
                              ? Image.network('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl', fit: BoxFit.cover,
                                errorBuilder: (_,__,___) => const Icon(Icons.broken_image))
                              : const Icon(Icons.image, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Product', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                              Text(listingName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                              const SizedBox(height: 4),
                              Text('$quantity $unit', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Price', style: TextStyle(fontSize: 16)),
                        Text('$currency $totalAmount', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                      ],
                    ),
                    const SizedBox(height: 8),
                     Text('Ordered on $formattedDate', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Buyer Details
            const Text('Buyer Information', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: Colors.grey[50], // Flat style
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey[300]!)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue[100],
                        child: Text(buyerName.isNotEmpty ? buyerName[0].toUpperCase() : 'B', style: TextStyle(color: Colors.blue[800])),
                      ),
                      title: Text(buyerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(buyer['email'] ?? 'No Email'),
                    ),
                    if (buyer['phone'] != null) ...[
                      const Divider(),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.phone, color: Colors.grey),
                        title: Text(buyer['phone']),
                        // visual density compact
                      ),
                    ]
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Actions
            if (status == 'pending')
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await ref.read(farmerRepositoryProvider).updateOrderStatus(order['id'], 'ready_for_pickup');
                      // Refresh dashboard provider
                      ref.refresh(farmerOrdersProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marked Ready for Pickup')));
                        Navigator.pop(context); // Go back
                      }
                    } catch (e) {
                      if (context.mounted) {
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Mark Ready for Pickup', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),

             if (status == 'ready_for_pickup')
               SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                     // Maybe mark as completed/delivered logic here if needed
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Mark as Handed Over', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
