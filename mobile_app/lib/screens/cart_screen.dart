import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/cart_item.dart';
import '../providers.dart';
import '../utils/format.dart';
import '../widgets/net_image.dart';
import '../widgets/qty_stepper.dart';
import 'checkout_screen.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cartProvider);
    final dealer = ref.watch(isDealerProvider);
    final cart = ref.read(cartProvider.notifier);
    final total = cartTotal(items, dealer: dealer);
    final short = dealer ? belowDealerMinimum(items) : const <CartItem>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(dealer ? 'Bulk order cart' : 'Cart'),
        actions: [
          if (items.isNotEmpty)
            TextButton(onPressed: cart.clear, child: const Text('Clear')),
        ],
      ),
      body: items.isEmpty
          ? const _EmptyCart()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final item = items[i];
                final p = item.product;
                final min = p.minQtyFor(dealer: dealer);
                return Dismissible(
                  key: ValueKey(p.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => cart.remove(p.id),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(16)),
                    child: const Icon(Icons.delete_outline),
                  ),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(width: 76, height: 76, child: NetImage(p.imageUrl)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(p.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('${rupees(p.priceFor(dealer: dealer))} each'),
                            if (dealer && item.qty < min)
                              Text('Minimum $min units',
                                  style: TextStyle(
                                      color: Theme.of(context).colorScheme.error, fontSize: 12)),
                            const SizedBox(height: 6),
                            Row(children: [
                              QtyStepper(
                                qty: item.qty,
                                min: min,
                                max: p.stock < min ? min : p.stock,
                                onChanged: (q) => cart.setQty(p.id, q),
                              ),
                              const Spacer(),
                              Text(rupees(item.lineTotal(dealer: dealer)),
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                            ]),
                          ]),
                        ),
                      ]),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    Text('Total (${ref.watch(cartCountProvider)} items)'),
                    const Spacer(),
                    Text(rupees(total),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: short.isNotEmpty
                        ? null
                        : () => Navigator.of(context)
                            .push(MaterialPageRoute(builder: (_) => const CheckoutScreen())),
                    child: Text(short.isNotEmpty ? 'Meet minimum quantities' : 'Proceed to checkout'),
                  ),
                ]),
              ),
            ),
    );
  }
}

class _EmptyCart extends StatelessWidget {
  const _EmptyCart();

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.shopping_cart_outlined, size: 72, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 12),
          const Text('Your cart is empty'),
        ]),
      );
}
