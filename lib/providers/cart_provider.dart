import 'package:flutter/material.dart';

import '../models/product.dart';

/// Represents a product and its selected quantity inside the shopping cart.
@immutable
class CartItem {
  const CartItem({
    required this.product,
    required this.quantity,
  });

  final Product product;
  final int quantity;

  double get subtotal => product.price * quantity;

  CartItem copyWith({
    Product? product,
    int? quantity,
  }) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}

/// Manages shopping cart items, quantities, totals, and listener updates.
class CartProvider extends ChangeNotifier {
  static const double standardDeliveryFee = 49.0;
  static const double freeDeliveryThreshold = 999.0;

  final Map<String, CartItem> _items = {};

  /// Unmodifiable view of cart entries keyed by [Product.id].
  Map<String, CartItem> get items => Map.unmodifiable(_items);

  /// List of all cart items in insertion order.
  List<CartItem> get itemList => List.unmodifiable(_items.values);

  /// Whether the cart currently has no items.
  bool get isEmpty => _items.isEmpty;

  /// Number of distinct products in the cart.
  int get uniqueItemCount => _items.length;

  /// Total quantity across all products in the cart.
  int get totalItemCount =>
      _items.values.fold(0, (sum, entry) => sum + entry.quantity);

  /// Sum of all item subtotals before delivery fee.
  double get subtotal =>
      _items.values.fold(0.0, (sum, entry) => sum + entry.subtotal);

  /// Delivery fee (free for empty carts or orders of ₹999 and above).
  double get deliveryFee {
    if (_items.isEmpty || subtotal >= freeDeliveryThreshold) {
      return 0.0;
    }
    return standardDeliveryFee;
  }

  /// Final payable amount including delivery fee.
  double get finalTotal => subtotal + deliveryFee;

  /// Returns the current quantity of [productId] in the cart.
  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  /// Adds [product] to the cart or increments its quantity if already present.
  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      increaseQuantity(product.id);
      return;
    }
    _items[product.id] = CartItem(product: product, quantity: 1);
    notifyListeners();
  }

  /// Increases the quantity of [productId] by 1 if present in the cart.
  void increaseQuantity(String productId) {
    final existing = _items[productId];
    if (existing == null) return;

    _items[productId] = existing.copyWith(quantity: existing.quantity + 1);
    notifyListeners();
  }

  /// Decreases the quantity of [productId] by 1, or removes it at zero.
  void decreaseQuantity(String productId) {
    final existing = _items[productId];
    if (existing == null) return;

    if (existing.quantity > 1) {
      _items[productId] = existing.copyWith(quantity: existing.quantity - 1);
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  /// Removes all quantities of [productId] from the cart.
  void removeItem(String productId) {
    if (_items.remove(productId) != null) {
      notifyListeners();
    }
  }

  /// Clears every item from the cart.
  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}

/// Exposes a [CartProvider] to descendant widgets using Flutter's [InheritedNotifier].
class CartProviderScope extends InheritedNotifier<CartProvider> {
  const CartProviderScope({
    super.key,
    required CartProvider cartProvider,
    required super.child,
  }) : super(notifier: cartProvider);

  /// Retrieves the nearest [CartProvider] from [context].
  static CartProvider of(BuildContext context, {bool listen = true}) {
    if (listen) {
      final scope =
          context.dependOnInheritedWidgetOfExactType<CartProviderScope>();
      assert(scope != null, 'No CartProviderScope found in widget tree.');
      return scope!.notifier!;
    }

    final element =
        context.getElementForInheritedWidgetOfExactType<CartProviderScope>();
    final scope = element?.widget as CartProviderScope?;
    assert(scope != null, 'No CartProviderScope found in widget tree.');
    return scope!.notifier!;
  }
}
