// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../models/order.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import '../widgets/product_card.dart';

const String orderSuccessRouteName = '/order-success';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod _payment = PaymentMethod.cashOnDelivery;
  bool _submitting = false;

  Future<void> _confirm() async {
    if (_submitting) return;
    final cart = CartProviderScope.of(context, listen: false);
    if (cart.isEmpty) return;

    setState(() => _submitting = true);
    try {
      if (_payment == PaymentMethod.upi) {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        if (!mounted) return;
      }
      final order = OrderProviderScope.of(context, listen: false).placeOrder(
        items: cart.itemList,
        subtotal: cart.subtotal,
        deliveryFee: cart.deliveryFee,
        totalAmount: cart.finalTotal,
        paymentMethod: _payment,
      );
      cart.clear();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(orderSuccessRouteName, arguments: order);
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to place order. Try again.'), behavior: SnackBarBehavior.floating),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartProviderScope.of(context);
    final hPad = MediaQuery.sizeOf(context).width >= 600 ? 24.0 : 16.0;

    return Scaffold(
      backgroundColor: kSoftPink,
      appBar: AppBar(title: const Text('Checkout'), backgroundColor: Colors.white),
      body: SafeArea(
        child: (cart.isEmpty && !_submitting)
            ? _EmptyState(onHome: () => Navigator.of(context).popUntil((r) => r.isFirst))
            : Column(children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 20),
                    children: [
                      _SectionCard(
                        title: 'Order Items (${cart.totalItemCount})',
                        child: Column(children: [
                          for (var i = 0; i < cart.itemList.length; i++) ...[
                            if (i > 0) Divider(height: 16, color: kBorderColor),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(cart.itemList[i].product.name,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontWeight: FontWeight.w600, color: kTextMain, fontSize: 13.5)),
                                      const SizedBox(height: 2),
                                      Text('Qty: ${cart.itemList[i].quantity} × ₹${formatInrPrice(cart.itemList[i].product.price)}',
                                          style: const TextStyle(fontSize: 12, color: kTextSub)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text('₹${formatInrPrice(cart.itemList[i].subtotal)}',
                                    style: const TextStyle(fontWeight: FontWeight.w700, color: kTextMain, fontSize: 13.5)),
                              ],
                            ),
                          ],
                        ]),
                      ),
                      const SizedBox(height: 14),
                      _SectionCard(
                        title: 'Price Details',
                        child: Column(children: [
                          _PriceRow('Subtotal', '₹${formatInrPrice(cart.subtotal)}'),
                          const SizedBox(height: 6),
                          _PriceRow('Delivery Fee',
                              cart.deliveryFee == 0 ? 'FREE' : '₹${formatInrPrice(cart.deliveryFee)}',
                              valueColor: cart.deliveryFee == 0 ? const Color(0xFF16A34A) : null),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Divider(height: 1, color: kBorderColor),
                          ),
                          _PriceRow('Total Payable', '₹${formatInrPrice(cart.finalTotal)}',
                              isBold: true, valueColor: kPrimaryPink),
                        ]),
                      ),
                      const SizedBox(height: 14),
                      _SectionCard(
                        title: 'Payment Method',
                        child: Column(children: [
                          _PayOption(
                            icon: Icons.payments_outlined,
                            title: PaymentMethod.cashOnDelivery.label,
                            subtitle: 'Pay when your order is delivered',
                            selected: _payment == PaymentMethod.cashOnDelivery,
                            onTap: _submitting ? null : () => setState(() => _payment = PaymentMethod.cashOnDelivery),
                          ),
                          const SizedBox(height: 10),
                          _PayOption(
                            icon: Icons.account_balance_outlined,
                            title: PaymentMethod.upi.label,
                            subtitle: 'Instant simulated UPI confirmation',
                            selected: _payment == PaymentMethod.upi,
                            onTap: _submitting ? null : () => setState(() => _payment = PaymentMethod.upi),
                          ),
                        ]),
                      ),
                    ],
                  ),
                ),
                _ConfirmBar(total: cart.finalTotal, submitting: _submitting, isUpi: _payment == PaymentMethod.upi, hPad: hPad,
                    onConfirm: (cart.isEmpty || _submitting) ? null : _confirm),
              ]),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: kTextMain)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow(this.label, this.value, {this.isBold = false, this.valueColor});

  final String label, value;
  final bool isBold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(fontWeight: isBold ? FontWeight.w700 : FontWeight.w500,
                color: isBold ? kTextMain : kTextSub, fontSize: isBold ? 14.5 : 13.5)),
        Text(value,
            style: TextStyle(fontWeight: FontWeight.w700, color: valueColor ?? kTextMain,
                fontSize: isBold ? 15 : 13.5)),
      ],
    );
  }
}

class _PayOption extends StatelessWidget {
  const _PayOption({required this.icon, required this.title, required this.subtitle,
      required this.selected, required this.onTap});

  final IconData icon;
  final String title, subtitle;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? kLightPink : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? kPrimaryPink : kBorderColor,
              width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? kPrimaryPink : kTextSub, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: kTextMain, fontSize: 13.5)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: kTextSub)),
                ],
              ),
            ),
            Icon(selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? kPrimaryPink : kTextSub, size: 20),
          ],
        ),
      ),
    );
  }
}

class _ConfirmBar extends StatelessWidget {
  const _ConfirmBar({required this.total, required this.submitting, required this.isUpi,
      required this.hPad, required this.onConfirm});

  final double total;
  final bool submitting, isUpi;
  final double hPad;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(hPad, 14, hPad, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [BoxShadow(color: Color(0x0E000000), blurRadius: 12, offset: Offset(0, -3))],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: onConfirm,
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryPink,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: submitting
              ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                  const SizedBox(width: 10),
                  Text(isUpi ? 'Confirming UPI…' : 'Placing Order…',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ])
              : Text('Confirm Order • ₹${formatInrPrice(total)}',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onHome});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.shopping_bag_outlined, size: 64, color: kPrimaryPink),
            const SizedBox(height: 16),
            const Text('Your cart is empty',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: kTextMain)),
            const SizedBox(height: 8),
            const Text('Add products before proceeding to checkout.',
                textAlign: TextAlign.center, style: TextStyle(color: kTextSub)),
            const SizedBox(height: 20),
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
