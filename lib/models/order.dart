import 'package:flutter/foundation.dart';

import '../providers/cart_provider.dart';

/// Supported payment methods for checkout.
enum PaymentMethod {
  cashOnDelivery('Cash on Delivery'),
  upi('UPI Payment');

  const PaymentMethod(this.label);

  final String label;
}

/// Lifecycle statuses for placed orders.
enum OrderStatus {
  placed('Placed'),
  processing('Processing'),
  delivered('Delivered');

  const OrderStatus(this.label);

  final String label;
}

/// Immutable snapshot of a confirmed customer order.
@immutable
class Order {
  const Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.totalAmount,
    required this.paymentMethod,
    required this.createdAt,
    this.status = OrderStatus.placed,
  });

  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double totalAmount;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final OrderStatus status;

  int get totalItemCount =>
      items.fold(0, (sum, item) => sum + item.quantity);
}
