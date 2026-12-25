import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../models/cart_item.dart';
import '../providers.dart';
import '../utils/format.dart';
import 'order_success_screen.dart';

/// Razorpay test key ID, passed at build time:
///   flutter run --dart-define=RAZORPAY_KEY_ID=rzp_test_xxx
const razorpayKeyId = String.fromEnvironment('RAZORPAY_KEY_ID');

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _address;
  late final TextEditingController _phone;
  final _razorpay = Razorpay();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider).value;
    _address = TextEditingController(text: user?.address ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _onError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _onWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _pay() {
    if (!_form.currentState!.validate()) return;
    if (razorpayKeyId.isEmpty) {
      _snack('Razorpay test key is not set. Run the app with '
          '--dart-define=RAZORPAY_KEY_ID=rzp_test_...');
      return;
    }
    final user = ref.read(currentUserProvider).value!;
    final total = cartTotal(ref.read(cartProvider), dealer: ref.read(isDealerProvider));
    setState(() => _busy = true);
    _razorpay.open({
      'key': razorpayKeyId,
      'amount': total * 100, // paise
      'currency': 'INR',
      'name': 'AquaPure',
      'description': user.isApprovedDealer ? 'Dealer bulk order' : 'AquaPure order',
      'prefill': {'contact': _phone.text.trim(), 'email': user.email},
      'theme': {'color': '#0077B6'},
    });
  }

  Future<void> _onSuccess(PaymentSuccessResponse r) async {
    final user = ref.read(currentUserProvider).value!;
    final items = ref.read(cartProvider);
    try {
      final id = await ref.read(dbProvider).placeOrder(
            user: user,
            items: items,
            address: _address.text,
            phone: _phone.text,
            paymentId: r.paymentId ?? '',
          );
      ref.read(cartProvider.notifier).clear();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => OrderSuccessScreen(orderId: id)));
    } catch (e) {
      // Paid but the order failed to save: show the payment ID so it can be traced.
      _snack('Payment ${r.paymentId} succeeded but the order could not be saved: $e');
      if (mounted) setState(() => _busy = false);
    }
  }

  void _onError(PaymentFailureResponse r) {
    if (mounted) setState(() => _busy = false);
    _snack(r.code == Razorpay.PAYMENT_CANCELLED
        ? 'Payment cancelled.'
        : 'Payment failed: ${r.message ?? 'unknown error'}');
  }

  void _onWallet(ExternalWalletResponse r) {
    if (mounted) setState(() => _busy = false);
    _snack('Selected wallet: ${r.walletName}');
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(cartProvider);
    final dealer = ref.watch(isDealerProvider);
    final total = cartTotal(items, dealer: dealer);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text('Delivery details', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          TextFormField(
            controller: _address,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(labelText: 'Delivery address'),
            validator: (v) => (v ?? '').trim().length < 10 ? 'Enter the full address' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
            validator: (v) =>
                RegExp(r'^[6-9]\d{9}$').hasMatch(v ?? '') ? null : 'Enter a 10-digit mobile number',
          ),
          const SizedBox(height: 24),
          Text('Order summary', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 10),
          Card(
            child: Column(children: [
              for (final i in items)
                ListTile(
                  dense: true,
                  title: Text(i.product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text('${i.qty} × ${rupees(i.product.priceFor(dealer: dealer))}'),
                  trailing: Text(rupees(i.lineTotal(dealer: dealer)),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Delivery'),
                trailing: Text('Free', style: TextStyle(color: Colors.green.shade700)),
              ),
              ListTile(
                title: const Text('Total', style: TextStyle(fontWeight: FontWeight.w800)),
                trailing: Text(rupees(total),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.lock_outline, size: 16, color: Theme.of(context).colorScheme.outline),
            const SizedBox(width: 6),
            const Expanded(child: Text('Payments by Razorpay (test mode)', style: TextStyle(fontSize: 12))),
          ]),
        ]),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _busy || items.isEmpty ? null : _pay,
            child: _busy
                ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                : Text('Pay ${rupees(total)}'),
          ),
        ),
      ),
    );
  }
}
