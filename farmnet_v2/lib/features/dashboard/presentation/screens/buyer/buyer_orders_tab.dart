import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BuyerOrdersTab extends ConsumerWidget {
  const BuyerOrdersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_bag, size: 64, color: Colors.blueGrey),
            SizedBox(height: 16),
            Text('My Orders', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text('Your past and current orders will be listed here'),
          ],
        ),
      ),
    );
  }
}
