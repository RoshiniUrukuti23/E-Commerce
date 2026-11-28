// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../providers/cart_provider.dart';
import 'product_card.dart';

class CartItemCard extends StatelessWidget {
  const CartItemCard({
    super.key,
    required this.item,
    required this.onIncrease,
    required this.onDecrease,
    required this.onRemove,
  });

  final CartItem item;
  final VoidCallback onIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final p = item.product;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 80,
              height: 80,
              child: ProductImage(imageUrl: p.imageUrl, fallbackIcon: p.icon, iconSize: 30),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(p.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: kTextMain, height: 1.3)),
                    ),
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: onRemove,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: const Color(0xFFFEE2E2), borderRadius: BorderRadius.circular(8)),
                        child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text('₹${formatInrPrice(p.price)} each',
                    style: const TextStyle(fontSize: 12, color: kTextSub)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _Stepper(onDecrease: onDecrease, onIncrease: onIncrease, quantity: item.quantity),
                    const Spacer(),
                    Text('₹${formatInrPrice(item.subtotal)}',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kPrimaryPink)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.quantity, required this.onDecrease, required this.onIncrease});

  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kSoftPink,
        borderRadius: BorderRadius.circular(10),
        border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Btn(icon: Icons.remove_rounded, onTap: onDecrease, color: kTextSub),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text('$quantity',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kTextMain)),
          ),
          _Btn(icon: Icons.add_rounded, onTap: onIncrease, color: kPrimaryPink),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  const _Btn({required this.icon, required this.onTap, required this.color});

  final IconData icon;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
