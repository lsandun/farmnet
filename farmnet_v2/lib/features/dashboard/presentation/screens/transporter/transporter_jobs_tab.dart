import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TransporterJobsTab extends ConsumerWidget {
  const TransporterJobsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.blue),
            SizedBox(height: 16),
            Text('Find Transport Jobs', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text('Available transport requests will appear here'),
          ],
        ),
      ),
    );
  }
}
