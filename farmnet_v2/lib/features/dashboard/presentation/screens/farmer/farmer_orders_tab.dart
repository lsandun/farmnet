import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FarmerOrdersTab extends ConsumerWidget {
  const FarmerOrdersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.list_alt, size: 64, color: Colors.blueGrey),
            SizedBox(height: 16),
            Text('Incoming Orders', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text('Orders from buyers will appear here'),
          ],
        ),
      ),
    );
  }
}
