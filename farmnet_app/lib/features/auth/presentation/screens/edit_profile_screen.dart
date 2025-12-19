import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crop_your_image/crop_your_image.dart';
import 'package:path_provider/path_provider.dart';
import '../providers/auth_provider.dart';
import '../../../../core/constants/app_urls.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Image State
  File? _pickedImage;
  final ImagePicker _picker = ImagePicker();
  final _cropController = CropController();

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

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      final imageBytes = await image.readAsBytes();
      if (mounted) {
        _showCropDialog(imageBytes);
      }
    }
  }

  void _showCropDialog(Uint8List imageBytes) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               Padding(
                 padding: const EdgeInsets.all(16.0),
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     const Text('Crop Image', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                     IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                   ],
                 ),
               ),
               SizedBox(
                 height: 400,
                 width: double.infinity,
                 child: Crop(
                    image: imageBytes,
                    controller: _cropController,
                    onCropped: (result) async {
                       // Handle cropped image result
                       if (result is CropSuccess) {
                          await _saveHasFile(result.croppedImage);
                          if(mounted) Navigator.pop(context);
                       } else if (result is CropFailure) {
                          debugPrint('Cropping failed: ${result.cause}');
                       }
                    },
                    aspectRatio: 1.0, // Square default
                    maskColor: Colors.black.withOpacity(0.5),
                    baseColor: Colors.black,
                    radius: 20,
                 ),
               ),
               Padding(
                 padding: const EdgeInsets.all(16.0),
                 child: SizedBox(
                   width: double.infinity,
                   child: ElevatedButton(
                     onPressed: () => _cropController.crop(),
                     style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                     child: const Text('Crop & Save', style: TextStyle(color: Colors.white)),
                   ),
                 ),
               )
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveHasFile(Uint8List bytes) async {
    final tempDir = await getTemporaryDirectory();
    final file = await File('${tempDir.path}/profile_crop_${DateTime.now().millisecondsSinceEpoch}.png').create();
    file.writeAsBytesSync(bytes);
    setState(() {
      _pickedImage = file;
    });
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
      // Pass imageFile to provider
      await ref.read(authProvider.notifier).updateProfile(data, imageFile: _pickedImage);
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
               // Profile Picture Section
              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: _pickedImage != null
                          ? FileImage(_pickedImage!) as ImageProvider
                          : (user.profileImage != null
                              ? NetworkImage('${AppUrls.baseUrl.replaceAll('/api', '')}/storage/${user.profileImage}')
                              : null),
                      child: (_pickedImage == null && user.profileImage == null)
                          ? const Icon(Icons.person, size: 60, color: Colors.grey)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: InkWell(
                        onTap: _pickImage,
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.green,
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              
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
