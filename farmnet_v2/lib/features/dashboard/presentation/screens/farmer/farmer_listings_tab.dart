import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:farmnet_v2/features/marketplace/data/marketplace_repository.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class FarmerListingsTab extends ConsumerStatefulWidget {
  const FarmerListingsTab({super.key});

  @override
  ConsumerState<FarmerListingsTab> createState() => _FarmerListingsTabState();
}

class _FarmerListingsTabState extends ConsumerState<FarmerListingsTab> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ref.read(marketplaceRepositoryProvider).getMyListings(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final listings = snapshot.data ?? [];

          if (listings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Icon(Icons.grass, size: 64, color: Colors.grey),
                   const SizedBox(height: 16),
                   Text(AppLocalizations.of(context)!.noListings),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: listings.length,
            padding: const EdgeInsets.all(8),
            itemBuilder: (context, index) {
              final item = listings[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: ListTile(
                  leading: (item['image_urls'] != null && (item['image_urls'] as List).isNotEmpty)
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            (item['image_urls'] as List)[0], // Show first image
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (c, e, s) => const Icon(Icons.broken_image),
                          ),
                        )
                      : const Icon(Icons.image),
                  title: Text(item['title'] ?? 'Untitled', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${item['available_qty_kg']} kg ${AppLocalizations.of(context)!.available}'),
                  trailing: Text('${AppLocalizations.of(context)!.currencyRs} ${item['price_per_kg']}${AppLocalizations.of(context)!.perKg}', 
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // Push and wait for result. If 'true' returned (or just back), refresh.
          // Since we use FutureBuilder with a direct future call in build, 
          // we need to setState to trigger a re-fetch, or extract fetch to a provider.
          // For simplicity, we just set state.
          await context.push('/add-listing');
          setState(() {}); 
        },
        label: Text(AppLocalizations.of(context)!.addListing),
        icon: const Icon(Icons.add),
        backgroundColor: Colors.green,
      ),
    );
  }
}
