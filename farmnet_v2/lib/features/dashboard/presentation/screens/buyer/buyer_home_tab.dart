import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:farmnet_v2/features/dashboard/presentation/screens/buyer/buyer_home_screen.dart';

class BuyerHomeTab extends ConsumerWidget {
  const BuyerHomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const BuyerHomeScreen();
  }
}
