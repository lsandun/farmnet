import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_urls.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../buyer/presentation/providers/buyer_provider.dart';
import '../providers/listing_provider.dart';
import '../../../../core/constants/districts.dart';

class ListingDetailScreen extends ConsumerWidget {
  final Map<String, dynamic> listing;

  const ListingDetailScreen({super.key, required this.listing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Parse fields defensively
    final int? id = listing['id']; // Needed for delete
    final title = listing['title'] ?? 'No Title';
    final description = listing['description'] ?? 'No Description available.';
    final price = listing['price_per_unit']?.toString() ?? listing['price']?.toString() ?? '0';
    final quantity = listing['quantity']?.toString() ?? '0';
    final minOrderQty = double.tryParse(listing['min_order_qty']?.toString() ?? '1') ?? 1.0;
    final unit = listing['unit'] ?? 'kg';
    final currency = listing['currency'] ?? 'LKR';
    final status = listing['status'] ?? 'Active';
    final address = listing['pickup_location_address'] ?? 'No Address Provided';
    final harvestDate = listing['harvest_date'] != null 
        ? listing['harvest_date'].toString().split('T')[0] 
        : 'N/A';
    final expiryDate = listing['expiry_date'] != null 
        ? listing['expiry_date'].toString().split('T')[0] 
        : 'N/A';

    // Image logic
    String? imageUrl;
    if (listing['images'] != null && (listing['images'] as List).isNotEmpty) {
      final firstImage = listing['images'][0];
      if (firstImage is String) {
        imageUrl = firstImage;
      } else if (firstImage is Map) {
        imageUrl = firstImage['image_path'] ?? firstImage['url'];
      }
    } else {
      imageUrl = listing['image_url'];
    }

    if (imageUrl != null && !imageUrl.startsWith('http')) {
       imageUrl = '${AppUrls.baseUrl.replaceAll('/api', '')}/storage/$imageUrl';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Listing Details')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            if (imageUrl != null)
              Image.network(
                imageUrl,
                height: 250,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 250,
                  width: double.infinity,
                  color: Colors.grey[200],
                  child: const  Icon(Icons.broken_image, size: 50, color: Colors.grey),
                ),
              )
            else
              Container(
                height: 250,
                width: double.infinity,
                color: Colors.grey[200],
                child: const Icon(Icons.image, size: 50, color: Colors.grey),
              ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header: Title & Status
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status.toUpperCase(),
                          style: TextStyle(
                            color: Colors.green[800],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Seller Info
                  if (listing['farmer'] != null)
                    InkWell(
                      onTap: () {
                         context.push('/farmer-profile', extra: {
                           'id': listing['farmer']['id'],
                           'name': listing['farmer']['name'],
                           'image': listing['farmer']['profile_image'] // Assuming this field exists or needs mapping
                         });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.green.shade100,
                              backgroundImage: listing['farmer']['profile_image'] != null
                                  ? NetworkImage('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/${listing['farmer']['profile_image']}')
                                  : null,
                              child: listing['farmer']['profile_image'] == null 
                                ? const Icon(Icons.person, color: Colors.green) 
                                : null,
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Sold by', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                                Text(
                                  listing['farmer']['name'] ?? 'Unknown Farmer',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue),
                                ),
                              ],
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Price & Quantity Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey[200]!),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                         BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Price',
                                style: TextStyle(color: Colors.grey[600], fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$currency $price / $unit',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        Container(height: 40, width: 1, color: Colors.grey[300]),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                'Quantity',
                                style: TextStyle(color: Colors.grey[600], fontSize: 14),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$quantity $unit',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
                  ),
                  const SizedBox(height: 24),

                  // Additional Details (Dates, Address)
                  _buildDetailRow(Icons.calendar_today, 'Harvest Date', harvestDate),
                  _buildDetailRow(Icons.event_busy, 'Expiry Date', expiryDate),
                  _buildDetailRow(Icons.location_on, 'Pickup Address', address),
                  
                  const SizedBox(height: 40),

                  // Action Buttons
                  if (ref.watch(authProvider).userId == listing['farmer_id']?.toString()) ...[
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          if (id == null) return;

                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Listing?'),
                              content: const Text(
                                  'Are you sure you want to delete this listing? This action cannot be undone.'),
                              actions: [
                                TextButton(
                                  onPressed: () => context.pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => context.pop(true),
                                  style: TextButton.styleFrom(
                                      foregroundColor: Colors.red),
                                  child: const Text('Delete'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true && context.mounted) {
                            final success = await ref
                                .read(listingProvider.notifier)
                                .deleteListing(id);
                            if (context.mounted) {
                              if (success) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Listing Deleted'),
                                      backgroundColor: Colors.green),
                                );
                                context.pop(); // Go back to dashboard
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Failed to delete listing'),
                                      backgroundColor: Colors.red),
                                );
                              }
                            }
                          }
                        },
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red),
                        label: const Text('Delete Listing',
                            style: TextStyle(color: Colors.red)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                        ),
                      ),
                    ),
                  ] else if (ref.watch(authProvider).userRole == 'buyer') ...[
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final double pricePerUnit =
                              double.tryParse(listing['price_per_unit']?.toString() ?? '0') ??
                                  0.0;
                          final double availableQty =
                              double.tryParse(listing['quantity']?.toString() ?? '0') ?? 0.0;
                          


                          // Convert Strings to nums for calculation
                          final TextEditingController qtyController = TextEditingController();
                          final TextEditingController addressController = TextEditingController(); 
                          String? selectedDistrict; // District Selection
                          String? errorText;
                          double total = 0.0;

                          showDialog(
                            context: context,
                            builder: (context) {
                              return StatefulBuilder(
                                builder: (context, setState) {
                                  return AlertDialog(
                                    title: const Text('Confirm Order'),
                                    content: SingleChildScrollView( 
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Enter available quantity (Max: $availableQty $unit):'),
                                          const SizedBox(height: 10),
                                          TextField(
                                            controller: qtyController,
                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                            decoration: InputDecoration(
                                              labelText: 'Quantity ($unit)',
                                              errorText: errorText,
                                              border: const OutlineInputBorder(),
                                            ),
                                            onChanged: (value) {
                                              setState(() {
                                                final input = double.tryParse(value);
                                                if (input == null) {
                                                  errorText = 'Invalid number';
                                                  total = 0.0;
                                                } else if (input <= 0) {
                                                  errorText = 'Quantity must be > 0';
                                                  total = 0.0;
                                                } else if (input < minOrderQty) {
                                                  errorText = 'Minimum order is $minOrderQty $unit';
                                                  total = 0.0;
                                                } else if (input > availableQty) {
                                                  errorText = 'Exceeds available quantity';
                                                  total = 0.0;
                                                } else {
                                                  errorText = null;
                                                  total = input * pricePerUnit;
                                                }
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 16),
                                          // Address Input
                                          const Text('Delivery Address:'),
                                          const SizedBox(height: 8),
                                          TextField(
                                            controller: addressController,
                                            decoration: const InputDecoration(
                                              labelText: 'Full Address',
                                              hintText: 'e.g. 123 Farm Road, City',
                                              border: OutlineInputBorder(),
                                            ),
                                            maxLines: 2,
                                            onChanged: (val) => setState(() {}), 
                                          ),
                                          const SizedBox(height: 10),
                                          // District Dropdown
                                          DropdownButtonFormField<String>(
                                            value: selectedDistrict,
                                            decoration: const InputDecoration(labelText: 'Delivery District', border: OutlineInputBorder()),
                                            items: sriLankaDistricts.map((d) {
                                              return DropdownMenuItem(
                                                value: d,
                                                child: Text(d),
                                              );
                                            }).toList(),
                                            onChanged: (v) {
                                              if (v != null) setState(() => selectedDistrict = v);
                                            },
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'Total: $currency ${total.toStringAsFixed(2)}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold, fontSize: 18),
                                          ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => context.pop(),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: errorText == null && total > 0 && addressController.text.isNotEmpty && selectedDistrict != null
                                          ? () async {
                                            if (id == null) return;
                                            final double qty = double.parse(qtyController.text);
                                            
                                            final success = await ref.read(buyerProvider.notifier).placeOrder(
                                              listingId: id,
                                              quantity: qty,
                                              price: pricePerUnit, 
                                              deliveryAddress: addressController.text,
                                              deliveryDistrict: selectedDistrict!, // Pass District
                                            );

                                            if (context.mounted) {
                                              Navigator.pop(context);
                                              if (success) {
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text('Order Placed Successfully!'), backgroundColor: Colors.green),
                                                );
                                                context.go('/buyer-home');
                                              } else {
                                                 ScaffoldMessenger.of(context).showSnackBar(
                                                  SnackBar(content: Text('Failed: ${ref.read(buyerProvider).error}'), backgroundColor: Colors.red),
                                                );
                                              }
                                            }
                                          } 
                                          : null, 
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Confirm'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.shopping_cart),
                        label: const Text('Buy Now'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
               const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
