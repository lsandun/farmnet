import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/listing_provider.dart';
import '../../../../core/constants/districts.dart'; // Import Districts

class AddListingScreen extends ConsumerStatefulWidget {
  const AddListingScreen({super.key});

  @override
  ConsumerState<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends ConsumerState<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _qtyController = TextEditingController();
  final _minQtyController = TextEditingController(text: '1'); // Default 1
  final _priceController = TextEditingController();
  // New Controllers
  final _addressController = TextEditingController();
  final _unitController = TextEditingController(text: 'kg'); // Default
  final _currencyController = TextEditingController(text: 'LKR'); // Default
  
  // Date Handling
  DateTime? _harvestDate;
  DateTime? _expiryDate;

  File? _selectedImage;
  String _selectedCategory = '1'; 
  String? _selectedDistrict; // District Selection
  
  final List<Map<String, String>> _categories = [
    {'id': '1', 'name': 'Vegetables'},
    {'id': '2', 'name': 'Fruits'},
    {'id': '3', 'name': 'Grains'},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _qtyController.dispose();
    _minQtyController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _unitController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isHarvestDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isHarvestDate) {
          _harvestDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedImage == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an image'), backgroundColor: Colors.red),
        );
        return;
      }
      if (_harvestDate == null || _expiryDate == null) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select dates'), backgroundColor: Colors.red),
        );
        return;
      }
      if (_selectedDistrict == null) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a district'), backgroundColor: Colors.red),
        );
        return;
      }

      final success = await ref.read(listingProvider.notifier).addListing(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        quantity: double.parse(_qtyController.text.trim()),
        minOrderQty: double.parse(_minQtyController.text.trim()),
        price: double.parse(_priceController.text.trim()),
        categoryId: int.parse(_selectedCategory),
        unit: _unitController.text.trim(),
        currency: _currencyController.text.trim(),
        pickupLocation: _addressController.text.trim(),
        pickupDistrict: _selectedDistrict!, // Pass District
        harvestDate: _harvestDate!.toIso8601String().split('T')[0], // Sending YYYY-MM-DD
        expiryDate: _expiryDate!.toIso8601String().split('T')[0],
        image: _selectedImage,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Listing Posted!'), backgroundColor: Colors.green),
        );
        context.pop();
      } else if (mounted) {
        final error = ref.read(listingProvider).error;
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text(error ?? 'Failed to post listing'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final listingState = ref.watch(listingProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('New Listing')),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Picker
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[400]!),
                      ),
                      child: _selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(_selectedImage!, fit: BoxFit.cover),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.add_a_photo, size: 40, color: Colors.grey),
                                const SizedBox(height: 8),
                                Text('Tap to add photo', style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Text Fields
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Title', border: OutlineInputBorder()),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                    maxLines: 3,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _qtyController,
                          decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder()),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 100,
                        child: TextFormField(
                          controller: _unitController,
                          decoration: const InputDecoration(labelText: 'Unit', border: OutlineInputBorder()),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _minQtyController,
                    decoration: const InputDecoration(labelText: 'Minimum Order Qty (Default: 1)', border: OutlineInputBorder()),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                       Expanded(
                        child: TextFormField(
                          controller: _priceController,
                          decoration: const InputDecoration(labelText: 'Price/Unit', border: OutlineInputBorder()),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 100,
                        child: TextFormField(
                          controller: _currencyController,
                          decoration: const InputDecoration(labelText: 'Currency', border: OutlineInputBorder()),
                          validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                   TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Pickup Address', border: OutlineInputBorder()),
                    maxLines: 2,
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),

                  // District Dropdown
                  DropdownButtonFormField<String>(
                    value: _selectedDistrict,
                    decoration: const InputDecoration(labelText: 'Pickup District', border: OutlineInputBorder()),
                    items: sriLankaDistricts.map((d) {
                      return DropdownMenuItem(
                        value: d,
                        child: Text(d),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedDistrict = v);
                    },
                    validator: (v) => v == null ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),

                  // Dates
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDate(context, true),
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Harvest Date', border: OutlineInputBorder()),
                            child: Text(
                              _harvestDate == null ? 'Select Date' : _harvestDate!.toLocal().toString().split(' ')[0],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDate(context, false),
                          child: InputDecorator(
                            decoration: const InputDecoration(labelText: 'Expiry Date', border: OutlineInputBorder()),
                            child: Text(
                              _expiryDate == null ? 'Select Date' : _expiryDate!.toLocal().toString().split(' ')[0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                    items: _categories.map((c) {
                      return DropdownMenuItem(
                        value: c['id'],
                        child: Text(c['name']!),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedCategory = v);
                    },
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: listingState.isLoading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        foregroundColor: Colors.white,
                      ),
                      child: const Text('Post Listing', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          if (listingState.isLoading)
            Container(
              color: Colors.black45,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
