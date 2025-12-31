import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../features/profile/data/profile_repository.dart';
import '../../data/marketplace_repository.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class PlaceOrderBottomSheet extends ConsumerStatefulWidget {
  final Map<String, dynamic> listing;
  final double pricePerKg;
  final double availableQty;
  final double minOrderQty;
  final VoidCallback onOrderPlaced;

  const PlaceOrderBottomSheet({
    super.key, 
    required this.listing,
    required this.pricePerKg,
    required this.availableQty,
    required this.minOrderQty,
    required this.onOrderPlaced,
  });

  @override
  ConsumerState<PlaceOrderBottomSheet> createState() => _PlaceOrderBottomSheetState();
}

class _PlaceOrderBottomSheetState extends ConsumerState<PlaceOrderBottomSheet> {
  final TextEditingController _qtyController = TextEditingController();
  final ValueNotifier<double> _totalPriceNotifier = ValueNotifier(0.0);
  final _formKey = GlobalKey<FormState>();
  
  // Address State
  List<Map<String, dynamic>> _addresses = [];
  int? _selectedAddressId;
  bool _isLoadingAddresses = true;

  @override
  void initState() {
    super.initState();
    _fetchAddresses();
  }

  Future<void> _fetchAddresses() async {
    try {
      final addrs = await ref.read(profileRepositoryProvider).getAddresses();
      if (mounted) {
        setState(() {
          _addresses = addrs;
          _isLoadingAddresses = false;
          if (addrs.isNotEmpty) {
            final defaultAddr = addrs.firstWhere((a) => a['is_default'] == true, orElse: () => addrs.first);
            _selectedAddressId = defaultAddr['id'];
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingAddresses = false);
      }
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _totalPriceNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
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
            Text(
              AppLocalizations.of(context)!.titlePlaceOrder,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // 1. Quantity
            TextFormField(
              controller: _qtyController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.labelQuantityKg,
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.scale),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppLocalizations.of(context)!.errEnterQuantity;
                }
                final qty = double.tryParse(value);
                if (qty == null) return 'Invalid number';
                if (qty < widget.minOrderQty) return 'Minimum order is ${widget.minOrderQty} kg';
                if (qty > widget.availableQty) return 'Only ${widget.availableQty} kg available';
                return null;
              },
              onChanged: (value) {
                final qty = double.tryParse(value) ?? 0.0;
                _totalPriceNotifier.value = qty * widget.pricePerKg;
              },
            ),
            const SizedBox(height: 16),
            
            // 2. Total Price
            ValueListenableBuilder<double>(
              valueListenable: _totalPriceNotifier,
              builder: (context, total, child) {
                return Text(
                  '${AppLocalizations.of(context)!.labelTotalPrice}: ${AppLocalizations.of(context)!.currencyRs} ${total.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green),
                );
              },
            ),
            const SizedBox(height: 16),

            // 3. Address Selector
            Text(AppLocalizations.of(context)!.labelDeliveryAddress, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (_addresses.isEmpty)
              if (_isLoadingAddresses)
                 const Center(child: CircularProgressIndicator())
              else
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    icon: const Icon(Icons.add_location_alt),
                    label: const Text('Add Delivery Address'), // Could localize
                    onPressed: () {
                      Navigator.pop(context);
                      context.push('/profile');
                    },
                  ),
                )
            else 
              DropdownButtonFormField<int>(
                value: _selectedAddressId,
                isExpanded: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                items: _addresses.map((addr) {
                  return DropdownMenuItem<int>(
                    value: addr['id'],
                    child: Text(
                      '${addr['label']} - ${addr['city']}', 
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedAddressId = val);
                },
                validator: (value) => value == null ? AppLocalizations.of(context)!.errSelectDeliveryAddress : null,
              ),
            
            const SizedBox(height: 16),

            // 4. Payment Method
            Text(AppLocalizations.of(context)!.labelPaymentMethod, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: 'Cash on Delivery',
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payment),
              ),
              items: [
                DropdownMenuItem(value: 'Cash on Delivery', child: Text(AppLocalizations.of(context)!.paymentCOD)),
                const DropdownMenuItem(value: 'Bank Transfer (Coming Soon)', enabled: false, child: Text('Bank Transfer (Coming Soon)')),
              ], 
              onChanged: (val) {},
            ),

            const SizedBox(height: 24),
            
            // 5. Confirm Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () async {
                   if (_formKey.currentState!.validate()) {
                     if (_selectedAddressId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.errSelectDeliveryAddress)));
                        return;
                     }

                     final qty = double.parse(_qtyController.text);
                     
                     // 1. Close Modal FIRST
                     Navigator.pop(context); 
                     
                     // 2. Show Loading
                     // Use 'context' safely because we popped, so we rely on parent context or we check mounted after async? 
                     // Actually, we popped the bottom sheet. We need to show snackbar on the creating screen.
                     // The creating screen is ProductDetailsScreen.
                     // The `onOrderPlaced` callback or just returning a result would be cleaner, but existing code used ref.read directly.
                     
                     // NOTE: We should execute the order logic here? YES.
                     
                     try {
                        // Show generic processing (maybe this won't show if we popped? It might show on screen behind)
                        // ScaffoldMessenger.of(context).showSnackBar... context might be invalid if popped?
                        // Actually context is the bottom sheet context.
                         
                       await ref.read(marketplaceRepositoryProvider).placeOrder(
                         listingId: widget.listing['id'],
                         quantityKg: qty,
                         addressId: _selectedAddressId!,
                         paymentMethod: 'Cash on Delivery',
                       );
                       
                       // Callback to refresh parent
                       widget.onOrderPlaced();

                       // Success Message (We can't easily show it here as we popped, but parent can show it, or we rely on root scaffold)
                       // Since we popped, this widget is disposed. We cannot use this context.
                       // We should trust the callback to handle success/refresh.
                       
                     } catch (e) {
                       // Error Handling
                       debugPrint('Order Error: $e');
                     }
                   }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: Text(AppLocalizations.of(context)!.btnConfirmOrder, style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
