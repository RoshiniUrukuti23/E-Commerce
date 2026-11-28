// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../main.dart';
import '../models/order.dart';
import 'product_card.dart';

class OrderCard extends StatefulWidget {
  const OrderCard({super.key, required this.order});

  final Order order;

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final o = widget.order;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.id,
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: kTextMain)),
                        const SizedBox(height: 3),
                        Text(
                          '${o.totalItemCount} ${o.totalItemCount == 1 ? 'item' : 'items'} · ${o.paymentMethod.label}',
                          style: const TextStyle(fontSize: 12, color: kTextSub),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadge(status: o.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                o.items.map((e) => '${e.product.name} ×${e.quantity}').join(', '),
                maxLines: _expanded ? null : 2,
                overflow: _expanded ? null : TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: kTextSub, height: 1.35),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('₹${formatInrPrice(o.totalAmount)}',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: kPrimaryPink)),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_expanded ? 'Hide' : 'Details',
                          style: const TextStyle(fontSize: 12, color: kPrimaryPink, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 2),
                      Icon(_expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                          size: 18, color: kPrimaryPink),
                    ],
                  ),
                ],
              ),
              if (_expanded) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Divider(height: 1, color: kBorderColor),
                ),
                const Text('Ordered Products',
                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: kTextMain)),
                const SizedBox(height: 8),
                for (var i = 0; i < o.items.length; i++) ...[
                  if (i > 0) const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.items[i].product.name,
                                style: const TextStyle(fontWeight: FontWeight.w600, color: kTextMain, fontSize: 13)),
                            Text('Qty: ${o.items[i].quantity} × ₹${formatInrPrice(o.items[i].product.price)}',
                                style: const TextStyle(fontSize: 11.5, color: kTextSub)),
                          ],
                        ),
                      ),
                      Text('₹${formatInrPrice(o.items[i].subtotal)}',
                          style: const TextStyle(fontWeight: FontWeight.w600, color: kTextMain, fontSize: 13)),
                    ],
                  ),
                ],
                Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1, color: kBorderColor)),
                _DR('Order ID', o.id),
                const SizedBox(height: 5),
                _DR('Payment', o.paymentMethod.label),
                const SizedBox(height: 5),
                _DR('Status', o.status.label),
                const SizedBox(height: 5),
                _DR('Subtotal', '₹${formatInrPrice(o.subtotal)}'),
                const SizedBox(height: 5),
                _DR('Delivery Fee', o.deliveryFee == 0 ? 'FREE' : '₹${formatInrPrice(o.deliveryFee)}'),
                const SizedBox(height: 8),
                _DR('Total', '₹${formatInrPrice(o.totalAmount)}', bold: true, valColor: kPrimaryPink),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    switch (status) {
      case OrderStatus.placed:
        bg = kLightPink; fg = kPrimaryPink;
      case OrderStatus.processing:
        bg = const Color(0xFFFEF3C7); fg = const Color(0xFFB45309);
      case OrderStatus.delivered:
        bg = const Color(0xFFDCFCE7); fg = const Color(0xFF16A34A);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(status.label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
    );
  }
}

class _DR extends StatelessWidget {
  const _DR(this.label, this.value, {this.bold = false, this.valColor});

  final String label, value;
  final bool bold;
  final Color? valColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(color: bold ? kTextMain : kTextSub,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500, fontSize: 12.5)),
        const SizedBox(width: 10),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.w700,
                  color: valColor ?? kTextMain, fontSize: bold ? 13.5 : 12.5)),
        ),
      ],
    );
  }
}
