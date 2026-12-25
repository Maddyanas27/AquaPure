import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/order.dart';
import '../providers.dart';
import '../utils/format.dart';
import '../widgets/net_image.dart';
import '../widgets/status_chip.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(orderProvider(orderId));
    return Scaffold(
      appBar: AppBar(title: Text('Order #${orderId.substring(0, 8).toUpperCase()}')),
      body: order.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load order.\n$e')),
        data: (o) => ListView(padding: const EdgeInsets.all(16), children: [
          Row(children: [
            Expanded(child: Text(formatDateTime(o.createdAt))),
            StatusChip(o.status),
          ]),
          const SizedBox(height: 16),
          if (o.status != 'cancelled') _Timeline(status: o.status),
          const SizedBox(height: 16),
          Card(
            child: Column(children: [
              for (final i in o.items)
                ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(width: 48, height: 48, child: NetImage(i.imageUrl)),
                  ),
                  title: Text(i.name, maxLines: 2, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${i.qty} × ${rupees(i.unitPrice)}'),
                  trailing: Text(rupees(i.qty * i.unitPrice),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Total paid', style: TextStyle(fontWeight: FontWeight.w800)),
                trailing: Text(rupees(o.total),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(children: [
              ListTile(
                leading: const Icon(Icons.location_on_outlined),
                title: const Text('Delivery address'),
                subtitle: Text(o.address),
              ),
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: const Text('Phone'),
                subtitle: Text('+91 ${o.phone}'),
              ),
              ListTile(
                leading: const Icon(Icons.payment_outlined),
                title: const Text('Razorpay payment ID'),
                subtitle: SelectableText(o.paymentId.isEmpty ? '—' : o.paymentId),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reached = orderStatuses.indexOf(status);
    return Row(children: [
      for (var i = 0; i < orderStatuses.length; i++) ...[
        Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= reached ? scheme.primary : scheme.surfaceContainerHighest,
            ),
            child: Icon(Icons.check, size: 16, color: i <= reached ? scheme.onPrimary : scheme.outline),
          ),
          const SizedBox(height: 4),
          Text(titleCase(orderStatuses[i]), style: const TextStyle(fontSize: 11)),
        ]),
        if (i < orderStatuses.length - 1)
          Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.only(bottom: 18),
              color: i < reached ? scheme.primary : scheme.surfaceContainerHighest,
            ),
          ),
      ],
    ]);
  }
}
