// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../models/order.dart';
import '../providers/order_provider.dart';
import '../widgets/product_card.dart';

const String myOrdersRouteName = '/my-orders';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, this.order});

  final Order? order;

  @override
  Widget build(BuildContext context) {
    final o = order ?? OrderProviderScope.of(context, listen: false).latestOrder;
    final hPad = MediaQuery.sizeOf(context).width >= 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: kSoftPink,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Order Confirmed'),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: o == null
            ? _MissingOrder(onHome: () => Navigator.of(context).popUntil((r) => r.isFirst))
            : SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(hPad, 20, hPad, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(),
                    const SizedBox(height: 20),
                    _DetailsCard(order: o),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pushNamed(myOrdersRouteName),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryPink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('View My Orders', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kPrimaryPink,
                        side: const BorderSide(color: kPrimaryPink),
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: const Text('Continue Shopping', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_rounded, size: 56, color: Color(0xFF16A34A)),
        ),
        const SizedBox(height: 16),
        const Text('Order Placed Successfully!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: kTextMain)),
        const SizedBox(height: 8),
        const Text('Thank you for shopping with us. Your order is confirmed.',
            textAlign: TextAlign.center,
            style: TextStyle(color: kTextSub, height: 1.4)),
      ],
    );
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Order Details',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kTextMain)),
          const SizedBox(height: 12),
          _InfoRow('Order ID', order.id),
          const SizedBox(height: 6),
          _InfoRow('Payment', order.paymentMethod.label),
          Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: kBorderColor)),
          Text('Items Ordered (${order.totalItemCount})',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: kTextMain)),
          const SizedBox(height: 10),
          for (var i = 0; i < order.items.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text('${order.items[i].product.name} × ${order.items[i].quantity}',
                      style: const TextStyle(color: kTextMain, fontWeight: FontWeight.w500, fontSize: 13.5)),
                ),
                const SizedBox(width: 10),
                Text('₹${formatInrPrice(order.items[i].subtotal)}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: kTextMain, fontSize: 13.5)),
              ],
            ),
          ],
          Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: kBorderColor)),
          _InfoRow('Total Amount', '₹${formatInrPrice(order.totalAmount)}',
              valueColor: kPrimaryPink, isBold: true),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value, {this.isBold = false, this.valueColor});

  final String label, value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(color: isBold ? kTextMain : kTextSub,
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w500, fontSize: 13.5)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.w700,
                  color: valueColor ?? kTextMain, fontSize: isBold ? 15 : 13.5)),
        ),
      ],
    );
  }
}

class _MissingOrder extends StatelessWidget {
  const _MissingOrder({required this.onHome});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.receipt_long_outlined, size: 56, color: kBorderColor),
            const SizedBox(height: 12),
            const Text('No order details available',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kTextMain)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onHome,
              style: ElevatedButton.styleFrom(backgroundColor: kPrimaryPink, foregroundColor: Colors.white, elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: const Text('Back to Home', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}
