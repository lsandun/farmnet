import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import '../../data/marketplace_repository.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> listing;

  const ProductDetailsScreen({super.key, required this.listing});

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();
  Timer? _timer;
  bool _isAutoScrolling = true;
  
  // State variable to hold up-to-date listing data
  late Map<String, dynamic> _listing;

  @override
  void initState() {
    super.initState();
    _listing = widget.listing; // Init with passed data
    _refreshListing(); // Fetch fresh data immediately
    _startAutoScroll();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _refreshListing() async {
    try {
      final updatedListing = await ref.read(marketplaceRepositoryProvider).getListing(_listing['id']);
      if (mounted) {
        setState(() {
          _listing = updatedListing;
        });
      }
    } catch (e) {
      debugPrint('Error refreshing listing: $e');
    }
  }

  void _startAutoScroll() {
    _timer?.cancel(); 
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (_isAutoScrolling && _pageController.hasClients && _pageController.page != null) {
        final List<dynamic> imageUrls = _listing['image_urls'] ?? []; // Use _listing
        if (imageUrls.length <= 1) return;

        int nextPage = _currentImageIndex + 1;
        if (nextPage >= imageUrls.length) {
          nextPage = 0;
          _pageController.animateToPage(
            nextPage,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        } else {
          _pageController.nextPage(
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      }
    });
  }

  void _stopAutoScroll() {
    _timer?.cancel();
  }
  
  void _showOrderModal(BuildContext context, double pricePerKg, double availableQty, double minOrderQty) {
    final TextEditingController _qtyController = TextEditingController();
    final ValueNotifier<double> _totalPriceNotifier = ValueNotifier(0.0);
    final _formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) { 
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(modalContext).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Place Order',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _qtyController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Quantity (kg)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.scale),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Please enter quantity';
                    final qty = double.tryParse(value);
                    if (qty == null) return 'Invalid number';
                    if (qty < minOrderQty) return 'Minimum order is $minOrderQty kg';
                    if (qty > availableQty) return 'Only $availableQty kg available';
                    return null;
                  },
                  onChanged: (value) {
                    final qty = double.tryParse(value) ?? 0.0;
                    _totalPriceNotifier.value = qty * pricePerKg;
                  },
                ),
                const SizedBox(height: 16),
                ValueListenableBuilder<double>(
                  valueListenable: _totalPriceNotifier,
                  builder: (context, total, child) {
                    return Text(
                      'Total Price: Rs. ${total.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                    );
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final qty = double.parse(_qtyController.text);
                        final totalPrice = _totalPriceNotifier.value;
                        
                        Navigator.pop(modalContext); 

                        try {
                           if (mounted) {
                             ScaffoldMessenger.of(context).showSnackBar(
                               const SnackBar(content: Text('Processing Order...')),
                             );
                           }

                          await ref.read(marketplaceRepositoryProvider).placeOrder(
                            listingId: _listing['id'],
                            farmerId: _listing['farmer_id'],
                            quantityKg: qty,
                            totalPrice: totalPrice,
                          );

                          // REFRESH LISTING DATA TO UPDATE STOCK IN UI
                          await _refreshListing();

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Order Placed Successfully! Stock Updated.')),
                            );
                            // Do not pop context here if you want them to see the updated stock
                            // context.pop(); 
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                            );
                          }
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Confirm Order', style: TextStyle(fontSize: 18)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Use the dynamic _listing state instead of widget.listing
    final listing = _listing; 
    
    final List<dynamic> imageUrls = listing['image_urls'] ?? [];
    final title = listing['title'] ?? 'Unknown Item';
    final price = (listing['price_per_kg'] as num?)?.toDouble() ?? 0.0;
    final qty = (listing['available_qty_kg'] as num?)?.toDouble() ?? 0.0; 
    final minQty = (listing['min_order_qty_kg'] as num?)?.toDouble() ?? 1.0;
    final description = listing['description'] ?? 'No description provided.';
    final harvestDate = listing['harvest_date'] != null 
        ? DateTime.parse(listing['harvest_date']).toLocal().toString().split(' ')[0] 
        : 'N/A';
    final expiryDate = listing['expiry_date'] != null 
        ? DateTime.parse(listing['expiry_date']).toLocal().toString().split(' ')[0] 
        : 'N/A';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          // 1. Image Slider
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (imageUrls.isNotEmpty)
                    GestureDetector(
                      onPanDown: (_) => _stopAutoScroll(),
                      onPanCancel: () => _startAutoScroll(),
                      onPanEnd: (_) => _startAutoScroll(),
                      child: SizedBox(
                        height: 300,
                        child: Stack(
                          children: [
                            PageView.builder(
                              controller: _pageController,
                              itemCount: imageUrls.length,
                              onPageChanged: (index) {
                                setState(() {
                                  _currentImageIndex = index;
                                });
                              },
                              itemBuilder: (context, index) {
                                return Image.network(
                                  imageUrls[index],
                                  fit: BoxFit.cover,
                                  errorBuilder: (c, e, s) => const Center(child: Icon(Icons.broken_image, size: 50)),
                                );
                              },
                            ),
                            // Dots Indicator
                            if (imageUrls.length > 1)
                              Positioned(
                                bottom: 10,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: imageUrls.asMap().entries.map((entry) {
                                    return Container(
                                      width: 8,
                                      height: 8,
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: _currentImageIndex == entry.key
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.5),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                          ],
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 250,
                      color: Colors.grey[200],
                      child: const Center(child: Icon(Icons.image, size: 100, color: Colors.grey)),
                    ),

                  // 2. Details Content
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title & Price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              'Rs. $price/kg',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Available: $qty kg', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                        const Divider(height: 32),

                        // Important Info Grid
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 3,
                          childAspectRatio: 1.5,
                          children: [
                            _buildInfoItem(Icons.shopping_basket, 'Min Order', '$minQty kg'),
                            _buildInfoItem(Icons.agriculture, 'Harvested', harvestDate),
                            _buildInfoItem(Icons.event_busy, 'Expires', expiryDate),
                          ],
                        ),
                        const Divider(height: 32),

                        // Description
                        const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(description, style: const TextStyle(fontSize: 16, height: 1.5)),
                        const SizedBox(height: 80), // Space for bottom bar
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: () => _showOrderModal(context, price, qty, minQty),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            ),
            child: const Text('Buy Now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.green, size: 20),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }
}
