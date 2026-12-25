import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/service_booking.dart';
import '../providers.dart';
import '../utils/format.dart';
import '../widgets/status_chip.dart';
import 'service_booking_form.dart';

class ServiceScreen extends ConsumerWidget {
  const ServiceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Service')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const ServiceBookingForm())),
        icon: const Icon(Icons.add),
        label: const Text('Book service'),
      ),
      body: bookings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Could not load bookings.\n$e')),
        data: (list) => list.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.handyman_outlined, size: 72, color: Theme.of(context).colorScheme.outline),
                    const SizedBox(height: 12),
                    const Text('Installation, repairs and filter changes',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    const Text('Book a technician visit and track it here.', textAlign: TextAlign.center),
                  ]),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) => _BookingCard(booking: list[i]),
              ),
      ),
    );
  }
}

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.booking});

  final ServiceBooking booking;

  IconData get _icon => switch (booking.type) {
        'Installation' => Icons.construction,
        'Repair / Complaint' => Icons.build_circle_outlined,
        _ => Icons.filter_alt_outlined,
      };

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Cancel this booking?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Keep')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cancel booking')),
        ],
      ),
    );
    if (ok == true) await ref.read(dbProvider).cancelBooking(booking.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = booking;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(child: Icon(_icon)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.type, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (b.productName.isNotEmpty) Text(b.productName, style: const TextStyle(fontSize: 13)),
              ]),
            ),
            StatusChip(b.status),
          ]),
          const SizedBox(height: 10),
          Text('${formatDate(b.preferredDate)}  ·  ${b.timeSlot}'),
          if (b.technician != null && b.technician!.isNotEmpty)
            Text('Technician: ${b.technician}'),
          Text(b.address, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Theme.of(context).colorScheme.outline, fontSize: 13)),
          if (b.status == 'open')
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: () => _cancel(context, ref), child: const Text('Cancel')),
            ),
        ]),
      ),
    );
  }
}
