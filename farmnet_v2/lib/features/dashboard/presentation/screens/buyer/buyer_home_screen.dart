import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/features/marketplace/data/marketplace_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class BuyerHomeScreen extends ConsumerStatefulWidget {
  const BuyerHomeScreen({super.key});

  @override
  ConsumerState<BuyerHomeScreen> createState() => _BuyerHomeScreenState();
}

class _BuyerHomeScreenState extends ConsumerState<BuyerHomeScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Vegetable', 'Fruit', 'Grains', 'Spices'];

  String _getLocalizedCategory(BuildContext context, String category) {
    final loc = AppLocalizations.of(context)!;
    switch (category) {
      case 'All': return loc.filterAll;
      case 'Vegetable': return loc.catVegetables;
      case 'Fruit': return loc.catFruits;
      case 'Grains': return loc.catGrains;
      case 'Spices': return loc.catSpices;
      default: return category;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.marketplaceTitle),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110), // Increased Height
          child: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              // Filter Chips
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = _selectedCategory == category;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(_getLocalizedCategory(context, category)), // Localized Label
                    onSelected: (selected) {
                      setState(() {
                         _selectedCategory = category;
                      });
                    },
                    backgroundColor: Colors.white,
                    selectedColor: Colors.green[100],
                    checkmarkColor: Colors.green,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.green[800] : Colors.black,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? Colors.green : Colors.grey[300]!,
                      ),
                    ),
                  ),
                );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: ref.read(marketplaceRepositoryProvider).getAllListings(
          category: _selectedCategory, 
          searchQuery: _searchQuery // Pass Search Query
        ),
        builder: (context, snapshot) {
          // ... rest of the code
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final listings = snapshot.data ?? [];

          if (listings.isEmpty) {
            return Center(child: Text(AppLocalizations.of(context)!.noDataFound));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: listings.length,
            itemBuilder: (context, index) {
              final item = listings[index];
              final imageUrls = item['image_urls'] as List?;
              final String? firstImage = (imageUrls != null && imageUrls.isNotEmpty) 
                  ? imageUrls[0] 
                  : null;

              return GestureDetector(
                onTap: () {
                  context.push('/product-details', extra: item);
                },
                child: Card(
                  elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          image: firstImage != null 
                            ? DecorationImage(image: NetworkImage(firstImage), fit: BoxFit.cover)
                            : null,
                        ),
                        child: firstImage == null 
                          ? const Icon(Icons.image, size: 40, color: Colors.grey) 
                          : null,
                      ),
                    ),
                    // Details
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item['title'] ?? 'Untitled', 
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${AppLocalizations.of(context)!.currencyRs} ${item['price_per_kg']}${AppLocalizations.of(context)!.perKg}',
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          Text(
                            '${item['available_qty_kg']} kg ${AppLocalizations.of(context)!.available}',
                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 4),
                          if (item['harvest_date'] != null)
                             Text(
                              'Harvest: ${DateTime.parse(item['harvest_date']).toLocal().toString().split(' ')[0]}',
                              style: const TextStyle(fontSize: 10, color: Colors.blueGrey),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
            },
          );
        },
      ),
    );
  }
}
