import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/auth_repository.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class RoleSelectionScreen extends ConsumerStatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  ConsumerState<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends ConsumerState<RoleSelectionScreen> {
  bool _isLoading = false;

  Future<void> _selectRole(String role) async {
    setState(() => _isLoading = true);
    try {
      await ref.read(authRepositoryProvider).updateUserRole(role);
      
      if (mounted) {
        if (role == 'farmer') context.go('/farmer-home');
        else if (role == 'buyer') context.go('/buyer-home');
        else if (role == 'transporter') context.go('/transporter-home');
        else context.go('/'); 
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating role: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.titleChooseRole)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                   Text(
                    AppLocalizations.of(context)!.subtitleHowToUse,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 32),
                  Expanded(
                    child: _RoleCard(
                      label: AppLocalizations.of(context)!.roleFarmer,
                      icon: Icons.grass,
                      color: Colors.green,
                      onTap: () => _selectRole('farmer'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _RoleCard(
                      label: AppLocalizations.of(context)!.roleBuyer,
                      icon: Icons.shopping_cart,
                      color: Colors.orange,
                      onTap: () => _selectRole('buyer'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _RoleCard(
                      label: AppLocalizations.of(context)!.roleTransporter,
                      icon: Icons.local_shipping,
                      color: Colors.blue,
                      onTap: () => _selectRole('transporter'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(width: 24),
            Text(
              label,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
