import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransporterDeliveriesTab extends ConsumerWidget {
  const TransporterDeliveriesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in, size: 64, color: Colors.blueGrey),
            SizedBox(height: 16),
            Text('My Deliveries', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text('Your accepted jobs will be listed here'),
          ],
        ),
      ),
    );
  }
}
