import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'transporter/transporter_jobs_tab.dart';
import 'transporter/transporter_deliveries_tab.dart';
import 'transporter/transporter_profile_tab.dart';

class TransporterDashboardScreen extends ConsumerStatefulWidget {
  const TransporterDashboardScreen({super.key});

  @override
  ConsumerState<TransporterDashboardScreen> createState() => _TransporterDashboardScreenState();
}

class _TransporterDashboardScreenState extends ConsumerState<TransporterDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = const [
    TransporterJobsTab(),
    TransporterDeliveriesTab(),
    TransporterProfileTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transporter Dashboard'),
        centerTitle: true,
      ),
      body: _tabs[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_shipping),
            label: 'Find Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_turned_in),
            label: 'My Deliveries',
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
