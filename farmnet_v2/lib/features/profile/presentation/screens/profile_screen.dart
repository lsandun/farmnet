import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:farmnet_v2/features/profile/data/profile_repository.dart';
import 'crop_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  File? _imageFile;
  bool _isLoading = false;
  String? _avatarUrl;
  
  // Addresses State
  List<Map<String, dynamic>> _addresses = [];
  bool _isLoadingAddresses = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _fetchAddresses();
  }

  Future<void> _fetchProfile() async {
    final data = await ref.read(profileRepositoryProvider).getProfile();
    if (data != null && mounted) {
      setState(() {
        _nameController.text = data['full_name'] ?? '';
        _phoneController.text = data['phone_number'] ?? '';
        _avatarUrl = data['avatar_url'];
      });
    }
  }

  Future<void> _fetchAddresses() async {
    setState(() => _isLoadingAddresses = true);
    final addresses = await ref.read(profileRepositoryProvider).getAddresses();
    if (mounted) {
      setState(() {
        _addresses = addresses;
        _isLoadingAddresses = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      // Use the custom CropScreen for ALL platforms (Mobile & Desktop)
      final croppedFile = await Navigator.push<File>(
        context,
        MaterialPageRoute(
          builder: (context) => CropScreen(imageFile: File(pickedFile.path)),
        ),
      );

      if (croppedFile != null) {
        setState(() => _imageFile = croppedFile);
        _updateProfile(updateImage: true);
      }
    }
  }

  Future<void> _updateProfile({bool updateImage = false}) async {
    setState(() => _isLoading = true);
    try {
      await ref.read(profileRepositoryProvider).updateProfile(
        imageFile: updateImage ? _imageFile : null,
        fullName: _nameController.text,
        phone: _phoneController.text,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile Updated Successfully!')),
      );
      if (updateImage) _fetchProfile(); // Refresh avatar URL
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // List of Sri Lankan Districts
  final List<String> sriLankaDistricts = [
    'Ampara', 'Anuradhapura', 'Badulla', 'Batticaloa', 'Colombo', 'Galle', 'Gampaha', 
    'Hambantota', 'Jaffna', 'Kalutara', 'Kandy', 'Kegalle', 'Kilinochchi', 'Kurunegala', 
    'Mannar', 'Matale', 'Matara', 'Monaragala', 'Mullaitivu', 'Nuwara Eliya', 
    'Polonnaruwa', 'Puttalam', 'Ratnapura', 'Trincomalee', 'Vavuniya'
  ];

  void _showAddAddressDialog() {
    final labelCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    // final districtCtrl = TextEditingController(); // Replaced by Dropdown
    String? _selectedDistrict;
    final contactCtrl = TextEditingController();
    final _formKey = GlobalKey<FormState>(); // Added form key for validation

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder( // Use StatefulBuilder for dropdown state
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add New Address'),
            content: SingleChildScrollView(
              child: Form( // Wrap in Form for validation
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: labelCtrl, 
                      decoration: const InputDecoration(labelText: 'Label (e.g. Home)'),
                      validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    TextFormField(
                        controller: addressCtrl, 
                        decoration: const InputDecoration(labelText: 'Address'),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    TextFormField(
                        controller: cityCtrl, 
                        decoration: const InputDecoration(labelText: 'City'),
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    // Dropdown for District
                    DropdownButtonFormField<String>(
                      value: _selectedDistrict,
                      decoration: const InputDecoration(labelText: 'District'),
                      items: sriLankaDistricts.map((district) {
                        return DropdownMenuItem(value: district, child: Text(district));
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedDistrict = val);
                      },
                      validator: (val) => val == null || val.isEmpty ? 'Please select a district' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                        controller: contactCtrl, 
                        decoration: const InputDecoration(labelText: 'Contact Number (Optional)'),
                        keyboardType: TextInputType.phone,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    Navigator.pop(context);
                    // Access parent state to show loading (requires caution if parent invalid, but ok here)
                    this.setState(() => _isLoadingAddresses = true);
                    try {
                      await ref.read(profileRepositoryProvider).addAddress(
                        label: labelCtrl.text,
                        addressLine: addressCtrl.text,
                        city: cityCtrl.text,
                        district: _selectedDistrict, // Use selected dropdown value
                        contactNumber: contactCtrl.text.isEmpty ? null : contactCtrl.text,
                      );
                      _fetchAddresses();
                    } catch(e) {
                       // Ideally show error
                    }
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        }
      ),
    );
  }

  Future<void> _deleteAddress(int id) async {
      setState(() => _isLoadingAddresses = true);
      await ref.read(profileRepositoryProvider).deleteAddress(id);
      _fetchAddresses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator()) 
        : SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 1. Avatar Section
              Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundImage: _imageFile != null 
                        ? FileImage(_imageFile!) 
                        : (_avatarUrl != null ? NetworkImage(_avatarUrl!) : null) as ImageProvider?,
                    child: _imageFile == null && _avatarUrl == null 
                        ? const Icon(Icons.person, size: 50) 
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.white,
                      child: IconButton(
                        icon: const Icon(Icons.camera_alt, size: 18),
                        onPressed: _pickImage,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 2. Personal Info Form
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone Number', border: OutlineInputBorder()),
                 keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _updateProfile(),
                  child: const Text('Save Details'),
                ),
              ),
              const Divider(height: 40),

              // 3. Address Book
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Addresses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: _showAddAddressDialog, icon: const Icon(Icons.add_circle)),
                ],
              ),
              
              if (_isLoadingAddresses)
                  const CircularProgressIndicator()
              else if (_addresses.isEmpty)
                  const Text('No addresses saved.', style: TextStyle(color: Colors.grey))
              else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _addresses.length,
                    itemBuilder: (context, index) {
                      final addr = _addresses[index];
                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.location_on),
                          title: Text(addr['label'] ?? 'Address'),
                          subtitle: Text('${addr['address_line']}, ${addr['city']}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteAddress(addr['id']),
                          ),
                        ),
                      );
                    },
                  ),
            ],
          ),
      ),
    );
  }
}
