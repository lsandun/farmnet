import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BuyerHomeTab extends ConsumerWidget {
  const BuyerHomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.store, size: 64, color: Colors.orange),
            SizedBox(height: 16),
            Text('Fresh Produce Marketplace', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text('Listings from farmers will appear here'),
          ],
        ),
      ),
    );
  }
}
