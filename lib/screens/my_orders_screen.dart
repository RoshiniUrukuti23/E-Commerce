// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../providers/order_provider.dart';
import '../widgets/order_card.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  void _goHome(BuildContext context) {
    final shell = context.findAncestorStateOfType<MainShellState>();
    if (shell != null) {
      shell.switchTab(0);
    } else {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final orders = OrderProviderScope.of(context).orders;
    final hPad = MediaQuery.sizeOf(context).width >= 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: kSoftPink,
      appBar: AppBar(
        title: const Text('My Orders'),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: orders.isEmpty
            ? _EmptyOrders(onShop: () => _goHome(context))
            : ListView.separated(
                padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 20),
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => OrderCard(order: orders[i]),
              ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({required this.onShop});

  final VoidCallback onShop;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: const BoxDecoration(color: kLightPink, shape: BoxShape.circle),
              child: const Icon(Icons.receipt_long_outlined, size: 48, color: kPrimaryPink),
            ),
            const SizedBox(height: 20),
            const Text('No orders yet',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kTextMain)),
            const SizedBox(height: 8),
            const Text('Start shopping and your orders will appear here.',
                textAlign: TextAlign.center, style: TextStyle(color: kTextSub, height: 1.4)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onShop,
              icon: const Icon(Icons.storefront_outlined, size: 18),
              label: const Text('Continue Shopping', style: TextStyle(fontWeight: FontWeight.w700)),
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryPink,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
