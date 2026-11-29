// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import 'models/order.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'screens/cart_screen.dart';
import 'screens/checkout_screen.dart';
import 'screens/home_screen.dart';
import 'screens/my_orders_screen.dart';
import 'screens/order_success_screen.dart';

// ─── Brand Palette ───────────────────────────────────────────────────────────
const kPrimaryPink  = Color(0xFFE88EAD);
const kLightPink    = Color(0xFFFCE8EF);
const kSoftPink     = Color(0xFFFFF4F7);
const kBorderColor  = Color(0xFFF0DCE3);
const kTextMain     = Color(0xFF292329);
const kTextSub      = Color(0xFF777078);
// ─────────────────────────────────────────────────────────────────────────────

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ECommerceApp());
}

class ECommerceApp extends StatefulWidget {
  const ECommerceApp({super.key});

  @override
  State<ECommerceApp> createState() => _ECommerceAppState();
}

class _ECommerceAppState extends State<ECommerceApp> {
  final CartProvider  _cartProvider  = CartProvider();
  final OrderProvider _orderProvider = OrderProvider();

  @override
  void dispose() {
    _cartProvider.dispose();
    _orderProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CartProviderScope(
      cartProvider: _cartProvider,
      child: OrderProviderScope(
        orderProvider: _orderProvider,
        child: MaterialApp(
          title: 'E-Commerce',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: kPrimaryPink,
              primary: kPrimaryPink,
              brightness: Brightness.light,
            ).copyWith(
              surface: Colors.white,
              onSurface: kTextMain,
            ),
            scaffoldBackgroundColor: kSoftPink,
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: kTextMain,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0.5,
              centerTitle: false,
              titleTextStyle: TextStyle(
                color: kTextMain,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
              iconTheme: IconThemeData(color: kTextMain),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: kPrimaryPink,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
            outlinedButtonTheme: OutlinedButtonThemeData(
              style: OutlinedButton.styleFrom(
                foregroundColor: kPrimaryPink,
                side: BorderSide(color: kPrimaryPink),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kBorderColor),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kBorderColor),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: kPrimaryPink, width: 1.5),
              ),
              hintStyle: const TextStyle(color: kTextSub),
              prefixIconColor: kTextSub,
              suffixIconColor: kTextSub,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: kBorderColor),
              ),
            ),
          ),
          initialRoute: '/',
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case cartRouteName:
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => const MainShell(initialIndex: 1),
                );
              case checkoutRouteName:
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => const CheckoutScreen(),
                );
              case orderSuccessRouteName:
                final order = settings.arguments as Order?;
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => OrderSuccessScreen(order: order),
                );
              case myOrdersRouteName:
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => const MainShell(initialIndex: 2),
                );
              case '/':
              default:
                return MaterialPageRoute<void>(
                  settings: settings,
                  builder: (_) => const MainShell(initialIndex: 0),
                );
            }
          },
        ),
      ),
    );
  }
}

/// Shell widget that wraps the four bottom-nav tabs.
/// Uses IndexedStack so tab state is preserved when switching.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  late int _currentIndex;

  void switchTab(int index) {
    if (_currentIndex != index) {
      setState(() => _currentIndex = index);
    }
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  static const _pages = <Widget>[
    HomeScreen(),
    CartScreen(),
    MyOrdersScreen(),
    _CustomerTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final cartCount = CartProviderScope.of(context).totalItemCount;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: _PinkBottomNav(
        currentIndex: _currentIndex,
        cartCount: cartCount,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

class _PinkBottomNav extends StatelessWidget {
  const _PinkBottomNav({
    required this.currentIndex,
    required this.cartCount,
    required this.onTap,
  });

  final int currentIndex;
  final int cartCount;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: kBorderColor)),
        boxShadow: [
          BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(icon: Icons.home_rounded,         outlinedIcon: Icons.home_outlined,          label: 'Home',      index: 0, currentIndex: currentIndex, onTap: onTap),
              _NavItemBadge(cartCount: cartCount,                                                                     label: 'Cart',      index: 1, currentIndex: currentIndex, onTap: onTap),
              _NavItem(icon: Icons.receipt_long_rounded, outlinedIcon: Icons.receipt_long_outlined,  label: 'My Orders', index: 2, currentIndex: currentIndex, onTap: onTap),
              _NavItem(icon: Icons.person_rounded,       outlinedIcon: Icons.person_outline_rounded, label: 'Customer',  index: 3, currentIndex: currentIndex, onTap: onTap),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.outlinedIcon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  final IconData icon;
  final IconData outlinedIcon;
  final String label;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final selected = currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? icon : outlinedIcon,
                size: 24, color: selected ? kPrimaryPink : kTextSub),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? kPrimaryPink : kTextSub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItemBadge extends StatelessWidget {
  const _NavItemBadge({
    required this.cartCount,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.onTap,
  });

  final int cartCount;
  final String label;
  final int index;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final selected = currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        customBorder: const CircleBorder(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: cartCount > 0,
              backgroundColor: kPrimaryPink,
              label: Text(cartCount > 99 ? '99+' : '$cartCount',
                  style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
              child: Icon(
                selected ? Icons.shopping_cart_rounded : Icons.shopping_cart_outlined,
                size: 24,
                color: selected ? kPrimaryPink : kTextSub,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? kPrimaryPink : kTextSub,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Minimal Customer / Profile tab (no extra screen required).
class _CustomerTab extends StatelessWidget {
  const _CustomerTab();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: kSoftPink,
      appBar: AppBar(
        title: const Text('E-Commerce'),
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: const BoxDecoration(
                      color: kLightPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.person_rounded, size: 48, color: kPrimaryPink),
                  ),
                  const SizedBox(height: 12),
                  Text('Guest Customer',
                      style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700, color: kTextMain)),
                  const SizedBox(height: 4),
                  Text('Welcome to E-Commerce!',
                      style: theme.textTheme.bodyMedium?.copyWith(color: kTextSub)),
                ],
              ),
            ),
            const SizedBox(height: 28),
            _InfoTile(icon: Icons.local_shipping_outlined, label: 'Free delivery on orders above ₹999'),
            _InfoTile(icon: Icons.verified_outlined,       label: 'Secure & simulated payments'),
            _InfoTile(icon: Icons.replay_outlined,          label: 'Easy returns & exchange policy'),
            _InfoTile(icon: Icons.headset_mic_outlined,    label: '24/7 customer support (simulated)'),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kLightPink,
                borderRadius: BorderRadius.circular(14),
                border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
              ),
              child: Row(children: [
                const Icon(Icons.info_outline_rounded, color: kPrimaryPink, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'This is a demo app. No real accounts or payments are processed.',
                    style: theme.textTheme.bodySmall?.copyWith(color: kTextSub, height: 1.4),
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: const Border.fromBorderSide(BorderSide(color: kBorderColor)),
        ),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(color: kLightPink, shape: BoxShape.circle),
            child: Icon(icon, color: kPrimaryPink, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: kTextMain, fontWeight: FontWeight.w500)),
          ),
        ]),
      ),
    );
  }
}
