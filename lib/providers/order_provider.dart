// ignore_for_file: deprecated_member_use, non_const_argument_for_const_parameter
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// Conditionally import dart:html for Web local storage without breaking non-web
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

import '../models/order.dart';
import '../models/product.dart';
import 'cart_provider.dart';

/// Manages placed orders with web localStorage persistence and exposes them reactively.
class OrderProvider extends ChangeNotifier {
  OrderProvider() {
    _loadOrdersFromStorage();
  }

  static const String _storageKey = 'ecommerce_placed_orders_v1';
  final List<Order> _orders = [];
  int _orderSequence = 0;

  /// Unmodifiable list of placed orders, newest first.
  List<Order> get orders => List.unmodifiable(_orders);

  /// Most recently placed order, if any.
  Order? get latestOrder => _orders.isEmpty ? null : _orders.first;

  String _generateOrderId(DateTime timestamp) {
    _orderSequence += 1;
    return 'ORD-${timestamp.millisecondsSinceEpoch}-$_orderSequence';
  }

  void _loadOrdersFromStorage() {
    if (!kIsWeb) return;
    try {
      final jsonString = html.window.localStorage[_storageKey];
      if (jsonString != null && jsonString.isNotEmpty) {
        final List<dynamic> list = jsonDecode(jsonString) as List<dynamic>;
        _orders.clear();
        for (final item in list) {
          if (item is Map<String, dynamic>) {
            _orders.add(_orderFromJson(item));
          }
        }
      }
    } catch (e) {
      debugPrint('Failed to load orders from storage: $e');
    }
  }

  void _saveOrdersToStorage() {
    if (!kIsWeb) return;
    try {
      final jsonList = _orders.map((o) => _orderToJson(o)).toList();
      html.window.localStorage[_storageKey] = jsonEncode(jsonList);
    } catch (e) {
      debugPrint('Failed to save orders to storage: $e');
    }
  }

  static Map<String, dynamic> _orderToJson(Order order) {
    return {
      'id': order.id,
      'subtotal': order.subtotal,
      'deliveryFee': order.deliveryFee,
      'totalAmount': order.totalAmount,
      'paymentMethod': order.paymentMethod.name,
      'status': order.status.name,
      'createdAt': order.createdAt.toIso8601String(),
      'items': order.items.map((item) => {
        'quantity': item.quantity,
        'product': {
          'id': item.product.id,
          'name': item.product.name,
          'category': item.product.category,
          'price': item.product.price,
          'description': item.product.description,
          'imageUrl': item.product.imageUrl,
          'iconCodePoint': item.product.icon.codePoint,
          'iconFontFamily': item.product.icon.fontFamily,
          'iconFontPackage': item.product.icon.fontPackage,
        }
      }).toList(),
    };
  }

  static Order _orderFromJson(Map<String, dynamic> json) {
    final itemsList = (json['items'] as List<dynamic>? ?? []).map((i) {
      final itemMap = i as Map<String, dynamic>;
      final pMap = itemMap['product'] as Map<String, dynamic>;
      final codePoint = (pMap['iconCodePoint'] as num?)?.toInt() ?? Icons.shopping_bag_outlined.codePoint;
      final fontFamily = pMap['iconFontFamily'] as String?;
      final fontPackage = pMap['iconFontPackage'] as String?;

      final product = Product(
        id: pMap['id'] as String? ?? '',
        name: pMap['name'] as String? ?? '',
        category: pMap['category'] as String? ?? '',
        price: (pMap['price'] as num?)?.toDouble() ?? 0.0,
        description: pMap['description'] as String? ?? '',
        imageUrl: pMap['imageUrl'] as String? ?? '',
        icon: IconData(codePoint, fontFamily: fontFamily, fontPackage: fontPackage),
      );
      return CartItem(
        product: product,
        quantity: (itemMap['quantity'] as num?)?.toInt() ?? 1,
      );
    }).toList();

    PaymentMethod method = PaymentMethod.cashOnDelivery;
    final pmStr = json['paymentMethod'] as String?;
    if (pmStr == 'upi') {
      method = PaymentMethod.upi;
    }

    OrderStatus status = OrderStatus.placed;
    final stStr = json['status'] as String?;
    if (stStr == 'processing') {
      status = OrderStatus.processing;
    } else if (stStr == 'delivered') {
      status = OrderStatus.delivered;
    }

    return Order(
      id: json['id'] as String? ?? 'ORD-0',
      items: List<CartItem>.unmodifiable(itemsList),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: method,
      status: status,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  /// Creates and stores an independent [Order] snapshot from the provided items.
  Order placeOrder({
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double totalAmount,
    required PaymentMethod paymentMethod,
  }) {
    if (items.isEmpty) {
      throw StateError('Cannot place an order with an empty cart.');
    }

    final now = DateTime.now();
    final order = Order(
      id: _generateOrderId(now),
      items: List<CartItem>.unmodifiable(items),
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      totalAmount: totalAmount,
      paymentMethod: paymentMethod,
      createdAt: now,
    );

    _orders.insert(0, order);
    _saveOrdersToStorage();
    notifyListeners();
    return order;
  }
}

/// Exposes an [OrderProvider] to descendant widgets using [InheritedNotifier].
class OrderProviderScope extends InheritedNotifier<OrderProvider> {
  const OrderProviderScope({
    super.key,
    required OrderProvider orderProvider,
    required super.child,
  }) : super(notifier: orderProvider);

  /// Retrieves the nearest [OrderProvider] from [context].
  static OrderProvider of(BuildContext context, {bool listen = true}) {
    if (listen) {
      final scope =
          context.dependOnInheritedWidgetOfExactType<OrderProviderScope>();
      assert(scope != null, 'No OrderProviderScope found in widget tree.');
      return scope!.notifier!;
    }

    final element =
        context.getElementForInheritedWidgetOfExactType<OrderProviderScope>();
    final scope = element?.widget as OrderProviderScope?;
    assert(scope != null, 'No OrderProviderScope found in widget tree.');
    return scope!.notifier!;
  }
}
