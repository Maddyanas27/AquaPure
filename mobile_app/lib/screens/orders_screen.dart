import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import '../utils/format.dart';
import '../widgets/status_chip.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(myOrdersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My orders')),
      body: orders.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load orders.\n$e')),
        data: (list) => list.isEmpty
            ? Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 72, color: Theme.of(context).colorScheme.outline),
                  const SizedBox(height: 12),
                  const Text('No orders yet'),
                ]),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final o = list[i];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id))),
                      title: Text('#${o.id.substring(0, 8).toUpperCase()}'
                          '${o.orderType == 'bulk' ? '  ·  Bulk' : ''}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${formatDateTime(o.createdAt)}\n'
                          '${o.itemCount} items  ·  ${rupees(o.total)}'),
                      isThreeLine: true,
                      trailing: StatusChip(o.status),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
