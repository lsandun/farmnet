import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/marketplace_repository.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class AddListingScreen extends ConsumerStatefulWidget {
  const AddListingScreen({super.key});

  @override
  ConsumerState<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends ConsumerState<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController();
  final _minQtyController = TextEditingController(text: '1.0');
  
  // Dynamic Product Selection
  List<Map<String, dynamic>> _allProductTypes = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  String? _selectedProductId;
  String _selectedProductName = '';
  
  final List<String> _categories = ['Vegetable', 'Fruit', 'Grains', 'Spices'];
  String _selectedCategory = 'Vegetable';
  bool _isFetchingProducts = true;

  DateTime? _harvestDate; // NEW
  DateTime? _expiryDate;
  XFile? _selectedImage; // REMOVED
  List<XFile> _selectedImages = []; // NEW: List of images
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _fetchProductTypes();
  }

  Future<void> _fetchProductTypes() async {
    try {
      final types = await ref.read(marketplaceRepositoryProvider).getProductTypes();
      if (mounted) {
        setState(() {
          _allProductTypes = types;
          _filterProducts();
          _isFetchingProducts = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isFetchingProducts = false);
      }
    }
  }

  void _filterProducts() {
    setState(() {
      _filteredProducts = _allProductTypes.where((p) => p['category'] == _selectedCategory).toList();
      _selectedProductId = null;
      _selectedProductName = '';
    });
  }

  Future<void> _pickImages() async {
    // Current count
    final int currentCount = _selectedImages.length;
    final int remainingSlots = 3 - currentCount;

    if (remainingSlots <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You have already selected 3 images.')), // Could localize this too
      );
      return;
    }

    final List<XFile> images = await _picker.pickMultiImage();
    
    if (images.isNotEmpty) {
      if (images.length > remainingSlots) {
        // Truncate and warn
        final validImages = images.take(remainingSlots).toList();
        setState(() {
          _selectedImages.addAll(validImages);
        });
        
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Limit reached! Only existing + new images (Max 3) are allowed. Extras discarded.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      } else {
        // Add all
        setState(() {
          _selectedImages.addAll(images);
        });
      }
    }
  }

  Future<void> _postListing() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errSelectImage)),
      );
      return;
    }
    if (_harvestDate == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errSelectHarvestDate)),
      );
      return;
    }
    if (_expiryDate == null) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errSelectExpiryDate)),
      );
      return;
    }
    if (_selectedProductName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.errSelectProduct)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(marketplaceRepositoryProvider).addListing(
        title: _selectedProductName, 
        description: _descController.text.trim(),
        pricePerKg: double.parse(_priceController.text.trim()),
        availableQty: double.parse(_qtyController.text.trim()),
        minOrderQty: double.parse(_minQtyController.text.trim()),
        category: _selectedCategory,
        images: _selectedImages, 
        harvestDate: _harvestDate!, // NEW
        expiryDate: _expiryDate!,
      );
      // ... success logic
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.msgListingAddedSuccess)),
        );
        context.pop(); 
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Something went wrong';
        if (e.toString().contains('row-level security') || e.toString().contains('403')) {
          errorMessage = 'Permission Denied: Please run the "complete_migration_v2.sql" script in Supabase.';
        } else {
          errorMessage = 'Error: $e';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage), 
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(label: 'OK', onPressed: () {}, textColor: Colors.white),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ... (dispose)

  @override
  void dispose() {
    _descController.dispose();
    _priceController.dispose();
    _qtyController.dispose();
    _minQtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Listing')),
      body: _isFetchingProducts 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Image Picker (Multi)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        // Add Button
                        GestureDetector(
                          onTap: _pickImages,
                          child: Container(
                            width: 100,
                            height: 100,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey),
                            ),
                            child: const Icon(Icons.add_a_photo, color: Colors.grey),
                          ),
                        ),
                        // Selected Images
                        ..._selectedImages.map((img) => Container(
                          width: 100,
                          height: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: kIsWeb 
                                ? NetworkImage(img.path) 
                                : FileImage(File(img.path)) as ImageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () => setState(() => _selectedImages.remove(img)),
                                  child: const CircleAvatar(
                                    radius: 10,
                                    backgroundColor: Colors.red,
                                    child: Icon(Icons.close, size: 12, color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                  if (_selectedImages.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 4.0),
                      child: Text('Add photos of your produce', style: TextStyle(color: Colors.grey)),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // 1. Category Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) {
                  if(v != null) {
                    setState(() => _selectedCategory = v);
                    _filterProducts();
                  }
                },
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              const SizedBox(height: 16),

              // 2. Product Dropdown (Filtered)
              DropdownButtonFormField<String>(
                value: _selectedProductId,
                hint: const Text('Select Produce'),
                items: _filteredProducts.map((type) {
                  return DropdownMenuItem<String>(
                    value: type['id'].toString(),
                    child: Text(type['name']),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                     final type = _filteredProducts.firstWhere((t) => t['id'].toString() == val);
                     setState(() {
                       _selectedProductId = val;
                       _selectedProductName = type['name'];
                     });
                  }
                },
                decoration: const InputDecoration(labelText: 'Produce Item'),
                validator: (v) => v == null ? AppLocalizations.of(context)!.errRequiredField : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: 'Description (e.g. Organic, Freshly picked)'),
                maxLines: 2,
                validator: (v) => v?.isNotEmpty == true ? null : AppLocalizations.of(context)!.errRequiredField,
              ),
              const SizedBox(height: 16),
              

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceController,
                      decoration: const InputDecoration(labelText: 'Price per Kg (LKR)'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v?.isNotEmpty == true ? null : AppLocalizations.of(context)!.errRequiredField,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _qtyController,
                      decoration: const InputDecoration(labelText: 'Available Qty (Kg)'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v?.isNotEmpty == true ? null : AppLocalizations.of(context)!.errRequiredField,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Min Order Qty
              TextFormField(
                controller: _minQtyController,
                decoration: const InputDecoration(labelText: 'Minimum Order Qty (Kg)'),
                keyboardType: TextInputType.number,
                validator: (v) => v?.isNotEmpty == true ? null : AppLocalizations.of(context)!.errRequiredField,
              ),
              const SizedBox(height: 16),

              // Harvest Date Picker
              ListTile(
                title: Text(_harvestDate == null 
                  ? 'Select Harvest Date' 
                  : 'Harvest Date: ${_harvestDate!.toLocal().toString().split(' ')[0]}'),
                subtitle: const Text('When was/will this be harvested?'),
                leading: const Icon(Icons.agriculture, color: Colors.brown),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: const BorderSide(color: Colors.grey)),
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now().subtract(const Duration(days: 30)), // Allow past dates
                    lastDate: DateTime.now().add(const Duration(days: 90)), // Allow future (pre-order)
                  );
                  if (date != null) {
                    setState(() => _harvestDate = date);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Expiry Date Picker
              ListTile(
                title: Text(_expiryDate == null 
                  ? 'Select Expiry Date' 
                  : 'Expiry Date: ${_expiryDate!.toLocal().toString().split(' ')[0]}'),
                leading: const Icon(Icons.event_busy, color: Colors.redAccent),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: const BorderSide(color: Colors.grey)),
                onTap: () async {
                  // Ensure harvest date selected first or use now
                  final firstDate = _harvestDate ?? DateTime.now(); 
                  final date = await showDatePicker(
                    context: context,
                    initialDate: firstDate.add(const Duration(days: 7)),
                    firstDate: firstDate,
                    lastDate: firstDate.add(const Duration(days: 365)),
                  );
                  if (date != null) {
                    setState(() => _expiryDate = date);
                  }
                },
              ),
              const SizedBox(height: 32),

              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: _isLoading ? null : _postListing,
                  child: _isLoading 
                    ? const CircularProgressIndicator.adaptive(backgroundColor: Colors.white)
                    : const Text('Post Listing'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
