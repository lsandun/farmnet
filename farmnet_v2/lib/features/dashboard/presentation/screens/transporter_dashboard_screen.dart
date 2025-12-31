import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../features/profile/data/profile_provider.dart';
import 'transporter/transporter_jobs_tab.dart';
import 'transporter/transporter_deliveries_tab.dart';

import 'package:farmnet_v2/l10n/app_localizations.dart';

class TransporterDashboardScreen extends ConsumerStatefulWidget {
  const TransporterDashboardScreen({super.key});

  @override
  ConsumerState<TransporterDashboardScreen> createState() => _TransporterDashboardScreenState();
}

class _TransporterDashboardScreenState extends ConsumerState<TransporterDashboardScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    // Moved tabs creation inside build to access context for localization
    final List<Widget> tabs = const [
      TransporterJobsTab(),
      TransporterDeliveriesTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.transporterDashboardTitle),
        centerTitle: true,
        actions: [
          Consumer(
            builder: (context, ref, child) {
              final profileAsync = ref.watch(profileProvider);
              return profileAsync.when(
                data: (profile) {
                  final avatarUrl = profile?['avatar_url'];
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: IconButton(
                      icon: CircleAvatar(
                        radius: 18,
                        backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl == null ? const Icon(Icons.person) : null,
                      ),
                      onPressed: () => context.push('/profile').then((_) => ref.refresh(profileProvider)),
                    ),
                  );
                },
                loading: () => const Padding(padding: EdgeInsets.only(right: 16.0), child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
                error: (err, stack) => IconButton(
                  icon: const Icon(Icons.person),
                  onPressed: () => context.push('/profile'),
                ),
              );
            },
          ),
        ],
      ),
      body: tabs[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.local_shipping),
            label: AppLocalizations.of(context)!.availableJobs,
          ),
          NavigationDestination(
            icon: const Icon(Icons.assignment_turned_in),
            label: AppLocalizations.of(context)!.myJobs,
          ),
        ],
      ),
    );
  }
}
