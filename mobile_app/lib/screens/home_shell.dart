import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import 'cart_screen.dart';
import 'catalog_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'service_screen.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid != null) ref.read(pushServiceProvider).register(uid);
  }

  @override
  Widget build(BuildContext context) {
    final dealer = ref.watch(isDealerProvider);
    final cartCount = ref.watch(cartCountProvider);

    // Service booking is a customer feature; dealers get shop, cart, orders, profile.
    final tabs = <({Widget page, NavigationDestination dest})>[
      (
        page: const CatalogScreen(),
        dest: const NavigationDestination(
            icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Shop'),
      ),
      (
        page: const CartScreen(),
        dest: NavigationDestination(
          icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart_outlined)),
          selectedIcon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.shopping_cart)),
          label: 'Cart',
        ),
      ),
      (
        page: const OrdersScreen(),
        dest: const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
      ),
      if (!dealer)
        (
          page: const ServiceScreen(),
          dest: const NavigationDestination(
              icon: Icon(Icons.build_outlined), selectedIcon: Icon(Icons.build), label: 'Service'),
        ),
      (
        page: const ProfileScreen(),
        dest: const NavigationDestination(
            icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
      ),
    ];
    final index = _tab.clamp(0, tabs.length - 1);

    return Scaffold(
      body: IndexedStack(index: index, children: [for (final t in tabs) t.page]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [for (final t in tabs) t.dest],
      ),
    );
  }
}
