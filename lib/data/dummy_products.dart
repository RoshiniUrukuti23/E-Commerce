// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/product.dart';

/// Static catalog of products displayed on the Home screen.
const List<Product> dummyProducts = [
  Product(
    id: 'p1',
    name: 'Wireless Headphones',
    category: 'Electronics',
    price: 2499,
    description: 'Over-ear Bluetooth headphones with active noise isolation.',
    imageUrl: 'assets/products/p1.jpg',
    icon: Icons.headphones_outlined,
  ),
  Product(
    id: 'p2',
    name: 'Smart Fitness Watch',
    category: 'Electronics',
    price: 3299,
    description: 'Water-resistant smartwatch with heart-rate and step tracking.',
    imageUrl: 'assets/products/p2.jpg',
    icon: Icons.watch_outlined,
  ),
  Product(
    id: 'p3',
    name: 'Portable Speaker',
    category: 'Electronics',
    price: 1799,
    description: 'Compact wireless speaker with rich bass and 12-hour battery.',
    imageUrl: 'assets/products/p3.jpg',
    icon: Icons.speaker_outlined,
  ),
  Product(
    id: 'p4',
    name: 'Cotton Casual Shirt',
    category: 'Fashion',
    price: 899,
    description: 'Breathable regular-fit 100% cotton shirt for everyday wear.',
    imageUrl: 'assets/products/p4.jpg',
    icon: Icons.checkroom_outlined,
  ),
  Product(
    id: 'p5',
    name: 'Running Sneakers',
    category: 'Fashion',
    price: 2199,
    description: 'Lightweight cushioned running shoes for daily training.',
    imageUrl: 'assets/products/p5.jpg',
    icon: Icons.directions_run_outlined,
  ),
  Product(
    id: 'p6',
    name: 'Classic Denim Jacket',
    category: 'Fashion',
    price: 1999,
    description: 'Durable washed denim jacket with button closure.',
    imageUrl: 'assets/products/p6.jpg',
    icon: Icons.dry_cleaning_outlined,
  ),
  Product(
    id: 'p7',
    name: 'Ceramic Coffee Mug',
    category: 'Home',
    price: 399,
    description: 'Minimalist matte ceramic mug suitable for hot and cold drinks.',
    imageUrl: 'assets/products/p7.jpg',
    icon: Icons.coffee_outlined,
  ),
  Product(
    id: 'p8',
    name: 'LED Desk Lamp',
    category: 'Home',
    price: 1199,
    description: 'Adjustable study lamp with warm and cool brightness modes.',
    imageUrl: 'assets/products/p8.jpg',
    icon: Icons.lightbulb_outline,
  ),
  Product(
    id: 'p9',
    name: 'Leather Wallet',
    category: 'Accessories',
    price: 699,
    description: 'Slim bifold wallet with multiple card slots and bill compartment.',
    imageUrl: 'assets/products/p9.jpg',
    icon: Icons.account_balance_wallet_outlined,
  ),
  Product(
    id: 'p10',
    name: 'Laptop Backpack',
    category: 'Accessories',
    price: 1499,
    description: 'Water-repellent commuter backpack with padded 15-inch sleeve.',
    imageUrl: 'assets/products/p10.jpg',
    icon: Icons.backpack_outlined,
  ),
];

/// Returns all unique categories prefixed with 'All'.
List<String> getAvailableCategories(List<Product> products) {
  final categories = <String>{'All'};
  for (final product in products) {
    categories.add(product.category);
  }
  return categories.toList(growable: false);
}
