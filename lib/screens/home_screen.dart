// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../data/dummy_products.dart';
import '../main.dart';
import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../widgets/product_card.dart';

const String cartRouteName = '/cart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  late final List<String> _categories = getAvailableCategories(dummyProducts);
  String _searchQuery = '';
  String _selectedCategory = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final q = _searchQuery.trim().toLowerCase();
    return dummyProducts.where((p) {
      final catOk = _selectedCategory == 'All' || p.category == _selectedCategory;
      final nameOk = q.isEmpty || p.name.toLowerCase().contains(q);
      return catOk && nameOk;
    }).toList(growable: false);
  }

  void _addToCart(Product product) {
    CartProviderScope.of(context, listen: false).addItem(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${product.name} added to cart'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: kPrimaryPink,
        duration: const Duration(seconds: 2),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: kSoftPink,
      appBar: AppBar(
        title: const Text('E-Commerce'),
        backgroundColor: Colors.white,
        actions: [
          _CartBadgeIcon(
            onTap: () {
              final shell = context.findAncestorStateOfType<MainShellState>();
              if (shell != null) {
                shell.switchTab(1);
              } else {
                Navigator.of(context).pushNamed(cartRouteName);
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _searchQuery = v),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),

            // Category chips
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final cat = _categories[i];
                  final sel = cat == _selectedCategory;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: sel,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                    selectedColor: kPrimaryPink,
                    backgroundColor: Colors.white,
                    side: BorderSide(color: sel ? kPrimaryPink : kBorderColor),
                    labelStyle: TextStyle(
                      color: sel ? Colors.white : kTextSub,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 13,
                    ),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // Products
            Expanded(
              child: filtered.isEmpty
                  ? _EmptySearch(
                      onReset: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _selectedCategory = 'All';
                        });
                      },
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
                      itemCount: filtered.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent: MediaQuery.sizeOf(context).width >= 600 ? 290 : 268,
                      ),
                      itemBuilder: (_, i) => ProductCard(
                        product: filtered[i],
                        onAddToCart: () => _addToCart(filtered[i]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartBadgeIcon extends StatelessWidget {
  const _CartBadgeIcon({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final count = CartProviderScope.of(context).totalItemCount;
    return IconButton(
      onPressed: onTap,
      tooltip: 'Cart',
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: kPrimaryPink,
        label: Text(count > 99 ? '99+' : '$count',
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off_rounded, size: 56, color: kBorderColor),
            const SizedBox(height: 12),
            const Text('No products found',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: kTextMain)),
            const SizedBox(height: 6),
            const Text('Try a different name or select another category.',
                textAlign: TextAlign.center,
                style: TextStyle(color: kTextSub)),
            const SizedBox(height: 18),
            OutlinedButton(onPressed: onReset, child: const Text('Reset filters')),
          ],
        ),
      ),
    );
  }
}
