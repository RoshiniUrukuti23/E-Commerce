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
    imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=400',
    icon: Icons.headphones_outlined,
  ),
  Product(
    id: 'p2',
    name: 'Smart Fitness Watch',
    category: 'Electronics',
    price: 3299,
    description: 'Water-resistant smartwatch with heart-rate and step tracking.',
    imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=400',
    icon: Icons.watch_outlined,
  ),
  Product(
    id: 'p3',
    name: 'Portable Speaker',
    category: 'Electronics',
    price: 1799,
    description: 'Compact wireless speaker with rich bass and 12-hour battery.',
    imageUrl: 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1?w=400',
    icon: Icons.speaker_outlined,
  ),
  Product(
    id: 'p4',
    name: 'Cotton Casual Shirt',
    category: 'Fashion',
    price: 899,
    description: 'Breathable regular-fit 100% cotton shirt for everyday wear.',
    imageUrl: 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400',
    icon: Icons.checkroom_outlined,
  ),
  Product(
    id: 'p5',
    name: 'Running Sneakers',
    category: 'Fashion',
    price: 2199,
    description: 'Lightweight cushioned running shoes for daily training.',
    imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=400',
    icon: Icons.directions_run_outlined,
  ),
  Product(
    id: 'p6',
    name: 'Classic Denim Jacket',
    category: 'Fashion',
    price: 1999,
    description: 'Durable washed denim jacket with button closure.',
    imageUrl: 'https://images.unsplash.com/photo-1543076447-215ad9ba6923?w=400',
    icon: Icons.dry_cleaning_outlined,
  ),
  Product(
    id: 'p7',
    name: 'Ceramic Coffee Mug',
    category: 'Home',
    price: 399,
    description: 'Minimalist matte ceramic mug suitable for hot and cold drinks.',
    imageUrl: 'https://images.unsplash.com/photo-1514228742587-6b1558fcca3d?w=400',
    icon: Icons.coffee_outlined,
  ),
  Product(
    id: 'p8',
    name: 'LED Desk Lamp',
    category: 'Home',
    price: 1199,
    description: 'Adjustable study lamp with warm and cool brightness modes.',
    imageUrl: 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=400',
    icon: Icons.lightbulb_outline,
  ),
  Product(
    id: 'p9',
    name: 'Leather Wallet',
    category: 'Accessories',
    price: 699,
    description: 'Slim bifold wallet with multiple card slots and bill compartment.',
    imageUrl: 'https://images.unsplash.com/photo-1627123424574-724758594e93?w=400',
    icon: Icons.account_balance_wallet_outlined,
  ),
  Product(
    id: 'p10',
    name: 'Laptop Backpack',
    category: 'Accessories',
    price: 1499,
    description: 'Water-repellent commuter backpack with padded 15-inch sleeve.',
    imageUrl: 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400',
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
