import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/l10n/app_localizations.dart';

class BuyerOrdersTab extends ConsumerWidget {
  const BuyerOrdersTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.shopping_bag, size: 64, color: Colors.blueGrey),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.orderHistory, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 8),
            Text(AppLocalizations.of(context)!.noOrdersYet),
          ],
        ),
      ),
    );
  }
}
