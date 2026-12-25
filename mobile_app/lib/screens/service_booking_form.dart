import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../models/service_booking.dart';
import '../providers.dart';
import '../utils/format.dart';
import 'map_picker_screen.dart';

class ServiceBookingForm extends ConsumerStatefulWidget {
  const ServiceBookingForm({super.key});

  @override
  ConsumerState<ServiceBookingForm> createState() => _ServiceBookingFormState();
}

class _ServiceBookingFormState extends ConsumerState<ServiceBookingForm> {
  final _form = GlobalKey<FormState>();
  final _product = TextEditingController();
  final _description = TextEditingController();
  late final TextEditingController _address;
  late final TextEditingController _phone;
  String _type = serviceTypes.first;
  String _slot = timeSlots.first;
  DateTime? _date;
  LatLng? _point;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider).value;
    _address = TextEditingController(text: user?.address ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    for (final c in [_product, _description, _address, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
      initialDate: _date ?? now.add(const Duration(days: 1)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickOnMap() async {
    final result = await Navigator.of(context).push<MapPick>(
        MaterialPageRoute(builder: (_) => MapPickerScreen(initial: _point)));
    if (result == null) return;
    setState(() {
      _point = result.point;
      if (result.address != null) _address.text = result.address!;
    });
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_date == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Choose a preferred date.')));
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(dbProvider).createBooking(
            user: ref.read(currentUserProvider).value!,
            type: _type,
            productName: _product.text,
            description: _description.text,
            preferredDate: _date!,
            timeSlot: _slot,
            address: _address.text,
            phone: _phone.text,
            lat: _point?.latitude,
            lng: _point?.longitude,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Service booked. We\'ll confirm a technician soon.')));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not book: $e')));
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    final repair = _type == 'Repair / Complaint';
    return Scaffold(
      appBar: AppBar(title: const Text('Book a service')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text('Service type', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final t in serviceTypes)
              ChoiceChip(label: Text(t), selected: _type == t, onSelected: (_) => setState(() => _type = t)),
          ]),
          const SizedBox(height: 18),
          TextFormField(
            controller: _product,
            decoration: const InputDecoration(labelText: 'Product (e.g. AquaPure RO+UV 8L)'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Which product is this for?' : null,
          ),
          gap,
          TextFormField(
            controller: _description,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(labelText: repair ? 'What\'s the problem?' : 'Notes (optional)'),
            validator: (v) => repair && (v ?? '').trim().isEmpty ? 'Describe the problem' : null,
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(_date == null ? 'Preferred date' : formatDate(_date)),
              ),
            ),
          ]),
          gap,
          DropdownButtonFormField<String>(
            initialValue: _slot,
            decoration: const InputDecoration(labelText: 'Time slot'),
            items: [for (final s in timeSlots) DropdownMenuItem(value: s, child: Text(s))],
            onChanged: (v) => setState(() => _slot = v ?? _slot),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: _pickOnMap,
            icon: Icon(_point == null ? Icons.map_outlined : Icons.check_circle_outline),
            label: Text(_point == null ? 'Pick location on map' : 'Location pinned · change'),
          ),
          gap,
          TextFormField(
            controller: _address,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Service address'),
            validator: (v) => (v ?? '').trim().length < 10 ? 'Enter the full address' : null,
          ),
          gap,
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Contact number', prefixText: '+91 '),
            validator: (v) =>
                RegExp(r'^[6-9]\d{9}$').hasMatch(v ?? '') ? null : 'Enter a 10-digit mobile number',
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : const Text('Confirm booking'),
          ),
        ]),
      ),
    );
  }
}
