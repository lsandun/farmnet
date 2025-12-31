import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:farmnet_v2/features/profile/data/profile_repository.dart';
import 'package:farmnet_v2/features/profile/data/profile_provider.dart';
import 'package:farmnet_v2/features/settings/data/settings_repository.dart';
import 'package:farmnet_v2/core/providers/language_provider.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';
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
  String _userRole = 'user';

  // Addresses State
  List<Map<String, dynamic>> _addresses = [];
  bool _isLoadingAddresses = false;

  // Vehicle State
  List<Map<String, dynamic>> _vehicleTypes = [];
  int? _selectedVehicleId;
  bool _isLoadingVehicles = false;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _fetchAddresses();
    _fetchVehicleData();
  }

  Future<void> _fetchProfile() async {
    final data = await ref.read(profileRepositoryProvider).getProfile();
    if (data != null && mounted) {
      setState(() {
        _nameController.text = data['full_name'] ?? '';
        _phoneController.text = data['phone_number'] ?? '';
        _avatarUrl = data['avatar_url'];
        _userRole = data['role'] ?? 'user';
      });
    }
  }

  Future<void> _fetchAddresses() async {
    setState(() => _isLoadingAddresses = true);
    try {
      final addresses = await ref.read(profileRepositoryProvider).getAddresses();
      if (mounted) {
        setState(() {
          _addresses = addresses;
          _isLoadingAddresses = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingAddresses = false);
    }
  }

  Future<void> _fetchVehicleData() async {
    setState(() => _isLoadingVehicles = true);
    try {
      final types = await ref.read(profileRepositoryProvider).getVehicleTypes();
      final currentId = await ref.read(profileRepositoryProvider).getTransporterVehicleId();
      
      if (mounted) {
        setState(() {
          _vehicleTypes = types;
          _selectedVehicleId = currentId;
          _isLoadingVehicles = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingVehicles = false);
    }
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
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
      if (updateImage) _fetchProfile();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateTransporterVehicle(int? newId) async {
    if (newId == null) return;
    try {
      await ref.read(profileRepositoryProvider).updateTransporterVehicle(newId);
      setState(() => _selectedVehicleId = newId);
      if(mounted) {
         Navigator.pop(context); // Close dialog
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vehicle Updated!')));
      }
    } catch (e) {
       if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // --- Dialogs ---

  void _showPersonalDetailsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.editPersonalDetails),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.fullName, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.phoneNumber, border: const OutlineInputBorder()),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateProfile();
            },
            child: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
  }

  void _showAddressBookDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => StatefulBuilder(
          builder: (context, setState) { // Use StatefulBuilder to manage local loading/list state if needed
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       const Text('My Address Book', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                       IconButton(
                         icon: const Icon(Icons.add_circle, color: Colors.green),
                         onPressed: () {
                           // Close bottom sheet and show add dialog, or show add dialog on top
                           // Showing dialog on top of bottom sheet is fine
                           _showAddAddressDialog(onSuccess: () { 
                             _fetchAddresses().then((_) {
                               if(mounted) setState((){}); // Refresh the list inside the sheet
                             });
                           });
                         },
                       ),
                     ],
                   ),
                   const Divider(),
                   Expanded(
                     child: _isLoadingAddresses
                     ? const Center(child: CircularProgressIndicator())
                     : _addresses.isEmpty
                        ? const Center(child: Text('No addresses saved.', style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            controller: scrollController,
                            itemCount: _addresses.length,
                            itemBuilder: (context, index) {
                              final addr = _addresses[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                  leading: const Icon(Icons.location_on_outlined),
                                  title: Text(addr['label'] ?? 'Address'),
                                  subtitle: Text('${addr['address_line']}, ${addr['city']}'),
                                  trailing: IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                                    onPressed: () async {
                                       await ref.read(profileRepositoryProvider).deleteAddress(addr['id']);
                                       await _fetchAddresses();
                                       if(mounted) setState((){});
                                    },
                                  ),
                                ),
                              );
                            },
                          ),
                   ),
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  void _showVehicleDetailsDialog() {
    if (_isLoadingVehicles) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Vehicle Type'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _vehicleTypes.map((v) {
              final isSelected = v['id'] == _selectedVehicleId;
              return RadioListTile<int>(
                title: Text(v['name']),
                subtitle: Text('${v['max_capacity_kg']}kg • Rs.${v['price_per_kg']}/kg'),
                value: v['id'],
                groupValue: _selectedVehicleId,
                onChanged: _updateTransporterVehicle,
                selected: isSelected,
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
        ],
      ),
    );
  }

  void _showAddAddressDialog({required VoidCallback onSuccess}) {
    final labelCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController();
    String? _selectedDistrict;
    final contactCtrl = TextEditingController();
    final _formKey = GlobalKey<FormState>();

    // List of Sri Lankan Districts
    final List<String> sriLankaDistricts = [
      'Ampara', 'Anuradhapura', 'Badulla', 'Batticaloa', 'Colombo', 'Galle', 'Gampaha', 
      'Hambantota', 'Jaffna', 'Kalutara', 'Kandy', 'Kegalle', 'Kilinochchi', 'Kurunegala', 
      'Mannar', 'Matale', 'Matara', 'Monaragala', 'Mullaitivu', 'Nuwara Eliya', 
      'Polonnaruwa', 'Puttalam', 'Ratnapura', 'Trincomalee', 'Vavuniya'
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Add New Address'),
            content: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: labelCtrl,
                      decoration: const InputDecoration(labelText: 'Label (e.g. Home)'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    TextFormField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(labelText: 'Address'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    TextFormField(
                      controller: cityCtrl,
                      decoration: const InputDecoration(labelText: 'City'),
                      validator: (v) => v!.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _selectedDistrict,
                      decoration: const InputDecoration(labelText: 'District'),
                      items: sriLankaDistricts.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                      onChanged: (val) => setState(() => _selectedDistrict = val),
                      validator: (val) => val == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: contactCtrl,
                      decoration: const InputDecoration(labelText: 'Contact (Optional)'),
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
                    Navigator.pop(context); // Close dialog first
                    // Trigger save
                    try {
                      await ref.read(profileRepositoryProvider).addAddress(
                            label: labelCtrl.text,
                            addressLine: addressCtrl.text,
                            city: cityCtrl.text,
                            district: _selectedDistrict,
                            contactNumber: contactCtrl.text.isEmpty ? null : contactCtrl.text,
                          );
                      onSuccess();
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error adding address: $e')));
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

  void _showTermsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Terms & Conditions'),
          content: FutureBuilder<List<String>>(
            future: Future.wait([
              ref.read(settingsRepositoryProvider).getSetting('terms_text'),
              ref.read(settingsRepositoryProvider).getSetting('support_phone'),
            ]),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 100,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final terms = snapshot.data?[0] ?? 'Could not load terms.';
              final phone = snapshot.data?[1] ?? 'N/A';

              return Container(
                constraints: const BoxConstraints(maxHeight: 400),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(terms, style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 10),
                      const Text('Contact Support:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone, size: 16, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(phone, style: const TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        );
      }
    );
  }

  // --- UI Components ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    Color? iconColor,
    bool showArrow = true,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? Colors.blue).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor ?? Colors.blue, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle, style: const TextStyle(fontSize: 12)) : null,
      trailing: showArrow ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey) : null,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Role Color
    Color roleColor = Colors.grey;
    if (_userRole.toLowerCase() == 'farmer') roleColor = Colors.green;
    if (_userRole.toLowerCase() == 'buyer') roleColor = Colors.orange;
    if (_userRole.toLowerCase() == 'transporter') roleColor = Colors.blue;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.profileTitle),
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- HEADER ---
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 55,
                        backgroundImage: _imageFile != null 
                            ? FileImage(_imageFile!) 
                            : (_avatarUrl != null ? NetworkImage(_avatarUrl!) : null) as ImageProvider?,
                        child: _imageFile == null && _avatarUrl == null 
                            ? const Icon(Icons.person, size: 60, color: Colors.grey) 
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _nameController.text.isNotEmpty ? _nameController.text : 'User Name',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _phoneController.text.isNotEmpty ? _phoneController.text : 'No phone number',
                    style: const TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: roleColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: roleColor.withOpacity(0.5)),
                    ),
                    child: Text(
                      _userRole.toUpperCase(),
                      style: TextStyle(color: roleColor, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            const Divider(height: 1),

            // --- ACCOUNT INFO ---
            _buildSectionHeader(AppLocalizations.of(context)!.accountInfo),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  _buildListTile(
                    icon: Icons.person_outline,
                    title: AppLocalizations.of(context)!.personalDetails,
                    subtitle: 'Name, Phone', // Could localize this too if strictly needed, but kept as is for now or use generic
                    onTap: _showPersonalDetailsDialog,
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildListTile(
                    icon: Icons.book_outlined,
                    title: AppLocalizations.of(context)!.addressBook,
                    subtitle: 'Manage saved addresses',
                    onTap: _showAddressBookDialog,
                  ),
                ],
              ),
            ),

            // --- ROLE SPECIFICS ---
            if (_userRole == 'transporter') ...[
              _buildSectionHeader(AppLocalizations.of(context)!.roleSpecifics),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                     _buildListTile(
                      icon: Icons.local_shipping_outlined,
                      title: 'Vehicle Details', // Missing key for this, keeping English for safety or add if user asked? User didn't ask for Vehicle Details key. 
                      subtitle: _selectedVehicleId != null 
                        ? _vehicleTypes.firstWhere((e) => e['id'] == _selectedVehicleId, orElse: () => {'name': 'Unknown'})['name'] 
                        : 'Select Vehicle',
                      onTap: _showVehicleDetailsDialog,
                    ),
                  ],
                ),
              ),
            ],
             if (_userRole == 'farmer') ...[
              _buildSectionHeader(AppLocalizations.of(context)!.roleSpecifics),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
                ),
                child: Column(
                  children: [
                     _buildListTile(
                      icon: Icons.agriculture_outlined,
                      title: AppLocalizations.of(context)!.farmDetails,
                      subtitle: AppLocalizations.of(context)!.farmDetailsSubtitle,
                      onTap: () {
                         context.push('/farmer-details');
                      },
                      iconColor: Colors.green,
                    ),
                  ],
                ),
              ),
            ],

            // --- APP SETTINGS ---
            _buildSectionHeader(AppLocalizations.of(context)!.appSettings),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  _buildListTile(
                    icon: Icons.compare_arrows,
                    title: AppLocalizations.of(context)!.switchRole,
                    subtitle: AppLocalizations.of(context)!.switchRoleSubtitle,
                    onTap: () => context.go('/role-selection'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildListTile(
                    icon: Icons.language,
                    title: AppLocalizations.of(context)!.language,
                    subtitle: 'English / සිංහල / தமிழ்',
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Select Language', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                const SizedBox(height: 10),
                                ListTile(
                                  leading: const Text('🇺🇸', style: TextStyle(fontSize: 24)),
                                  title: const Text('English'),
                                  onTap: () {
                                    ref.read(languageProvider.notifier).setLocale(const Locale('en'));
                                    Navigator.pop(context);
                                  },
                                ),
                                ListTile(
                                  leading: const Text('🇱🇰', style: TextStyle(fontSize: 24)),
                                  title: const Text('Sinhala (සිංහල)'),
                                  onTap: () {
                                    ref.read(languageProvider.notifier).setLocale(const Locale('si'));
                                    Navigator.pop(context);
                                  },
                                ),
                                ListTile(
                                  leading: const Text('🇱🇰', style: TextStyle(fontSize: 24)),
                                  title: const Text('Tamil (தமிழ்)'),
                                  onTap: () {
                                    ref.read(languageProvider.notifier).setLocale(const Locale('ta'));
                                    Navigator.pop(context);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildListTile(
                    icon: Icons.description_outlined,
                    title: AppLocalizations.of(context)!.termsConditions,
                    onTap: _showTermsDialog,
                  ),
                  const Divider(height: 1, indent: 56),
                  FutureBuilder<String>(
                    future: ref.read(settingsRepositoryProvider).getSetting('app_version'),
                    builder: (context, snapshot) {
                      return _buildListTile(
                        icon: Icons.info_outline,
                        title: AppLocalizations.of(context)!.appVersion,
                        subtitle: snapshot.hasData ? '${snapshot.data} (Latest)' : 'Loading...',
                        onTap: () {},
                        showArrow: false,
                      );
                    },
                  ),
                ],
              ),
            ),

            // --- FOOTER ---
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    foregroundColor: Colors.red,
                  ),
                  onPressed: () async {
                    await Supabase.instance.client.auth.signOut();
                    if(mounted) context.go('/login');
                  },
                  child: Text(AppLocalizations.of(context)!.logout, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
