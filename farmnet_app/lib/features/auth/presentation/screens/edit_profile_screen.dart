import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Common Controllers
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  // Role Specific Controllers
  late TextEditingController _farmNameController; // Farmer
  late TextEditingController _vehicleNumberController; // Transporter
  late TextEditingController _addressController; // Farmer, Transporter, Buyer

  // Dropdown values
  String? _selectedVehicleType;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    
    // Initialize with existing data if available
    _farmNameController = TextEditingController(text: user?.farmerDetails?['farm_name'] ?? '');
    
    // Address field shared across roles but stored differently?
    // Based on backend ProfileController:
    // Farmer: location_address
    // Transporter: location_address
    // Buyer: location_address
    // So we can map this common controller to the right field.
    String initialAddress = '';
    if (user?.role == 'farmer') initialAddress = user?.farmerDetails?['location_address'] ?? '';
    if (user?.role == 'transporter') initialAddress = user?.transporterDetails?['location_address'] ?? '';
    if (user?.role == 'buyer') initialAddress = user?.buyerDetails?['location_address'] ?? '';
    
    _addressController = TextEditingController(text: initialAddress);

    _vehicleNumberController = TextEditingController(text: user?.transporterDetails?['vehicle_number'] ?? '');
    _selectedVehicleType = user?.transporterDetails?['vehicle_type'];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _farmNameController.dispose();
    _vehicleNumberController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final currentUser = ref.read(authProvider).user;
    if (currentUser == null) return;

    // Collect Data
    final Map<String, dynamic> data = {
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
    };

    if (currentUser.role == 'farmer') {
      data['farm_name'] = _farmNameController.text.trim();
      data['location_address'] = _addressController.text.trim();
    } else if (currentUser.role == 'transporter') {
      data['vehicle_type'] = _selectedVehicleType;
      data['vehicle_number'] = _vehicleNumberController.text.trim();
      data['location_address'] = _addressController.text.trim();
    } else if (currentUser.role == 'buyer') {
      data['location_address'] = _addressController.text.trim();
    }

    try {
      await ref.read(authProvider.notifier).updateProfile(data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update profile: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final isLoading = ref.watch(authProvider).isLoading;

    if (user == null) return const Scaffold(body: Center(child: Text("User not found")));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Common Fields
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
                validator: (value) => value == null || value.isEmpty ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone)),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),

              // Farmer Specific
              if (user.role == 'farmer') ...[
                const Divider(),
                const Text('Farmer Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _farmNameController,
                  decoration: const InputDecoration(labelText: 'Farm Name', prefixIcon: Icon(Icons.landscape)),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Farm Address', prefixIcon: Icon(Icons.location_on)),
                ),
              ],

              // Transporter Specific
              if (user.role == 'transporter') ...[
                const Divider(),
                const Text('Transporter Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedVehicleType,
                  decoration: const InputDecoration(labelText: 'Vehicle Type', prefixIcon: Icon(Icons.local_shipping)),
                  items: ['Lorry', 'Van', 'Three-wheeler', 'Motorbike'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    setState(() {
                      _selectedVehicleType = newValue;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _vehicleNumberController,
                  decoration: const InputDecoration(labelText: 'Vehicle Number', prefixIcon: Icon(Icons.numbers)),
                  textCapitalization: TextCapitalization.characters,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Base Location', prefixIcon: Icon(Icons.pin_drop)),
                ),
              ],

              // Buyer Specific
              if (user.role == 'buyer') ...[
                const Divider(),
                const Text('Buyer Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(labelText: 'Delivery Address', prefixIcon: Icon(Icons.home)),
                ),
              ],

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isLoading ? null : _saveProfile,
                 style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save Changes', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
