// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../providers/cart_provider.dart';
import '../widgets/cart_item.dart';
import '../widgets/product_card.dart';

const String checkoutRouteName = '/checkout';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  void _remove(BuildContext context, CartItem item) {
    CartProviderScope.of(context, listen: false).removeItem(item.product.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${item.product.name} removed'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kPrimaryPink,
        duration: const Duration(seconds: 2),
      ));
  }

  void _backToHome(BuildContext context) {
    final shell = context.findAncestorStateOfType<MainShellState>();
    if (shell != null) {
      shell.switchTab(0);
    } else {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartProviderScope.of(context);
    final items = cart.itemList;
    final hPad = MediaQuery.sizeOf(context).width >= 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: kSoftPink,
      appBar: AppBar(
        title: const Text('My Cart'),
        backgroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: cart.isEmpty
            ? _EmptyCart(onShop: () => _backToHome(context))
            : Column(children: [
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 14),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => CartItemCard(
                      item: items[i],
                      onIncrease: () => cart.increaseQuantity(items[i].product.id),
                      onDecrease: () => cart.decreaseQuantity(items[i].product.id),
                      onRemove: () => _remove(context, items[i]),
                    ),
                  ),
                ),
                _Summary(
                  totalItems: cart.totalItemCount,
                  subtotal: cart.subtotal,
                  deliveryFee: cart.deliveryFee,
                  finalTotal: cart.finalTotal,
                  hPad: hPad,
                  onCheckout: () => Navigator.of(context).pushNamed(checkoutRouteName),
                ),
              ]),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.totalItems,
    required this.subtotal,
    required this.deliveryFee,
    required this.finalTotal,
    required this.hPad,
    required this.onCheckout,
  });

  final int totalItems;
  final double subtotal, deliveryFee, finalTotal;
  final double hPad;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final free = deliveryFee == 0;
    return Container(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Color(0x0E000000), blurRadius: 12, offset: Offset(0, -3))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Order Summary',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: kTextMain)),
          const SizedBox(height: 10),
          _Row(label: 'Items ($totalItems)', value: '₹${formatInrPrice(subtotal)}'),
          const SizedBox(height: 6),
          _Row(label: 'Delivery', value: free ? 'FREE' : '₹${formatInrPrice(deliveryFee)}',
              valueColor: free ? const Color(0xFF16A34A) : null),
          if (!free) ...[
            const SizedBox(height: 4),
            const Text('Free delivery on orders ₹999+',
                style: TextStyle(fontSize: 11, color: kTextSub)),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: kBorderColor),
          ),
          _Row(
            label: 'Total',
            value: '₹${formatInrPrice(finalTotal)}',
            isBold: true,
            valueColor: kPrimaryPink,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: onCheckout,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Proceed to Checkout',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.isBold = false, this.valueColor});

  final String label, value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final ts = isBold
        ? const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: kTextMain)
        : const TextStyle(fontWeight: FontWeight.w500, fontSize: 13.5, color: kTextSub);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: ts),
        Text(value, style: ts.copyWith(color: valueColor ?? (isBold ? kTextMain : kTextMain))),
      ],
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart({required this.onShop});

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
              child: const Icon(Icons.shopping_bag_outlined, size: 48, color: kPrimaryPink),
            ),
            const SizedBox(height: 20),
            const Text('Your cart is empty',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kTextMain)),
            const SizedBox(height: 8),
            const Text('Explore our products and find something you love.',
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
