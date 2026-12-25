import 'package:material_ui/material_ui.dart';

import 'order_detail_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  const OrderSuccessScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(children: [
            const Spacer(),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.elasticOut,
              builder: (_, t, child) => Transform.scale(scale: t, child: child),
              child: Icon(Icons.check_circle_rounded, size: 110, color: Colors.green.shade600),
            ),
            const SizedBox(height: 20),
            Text('Order placed!',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Order #${orderId.substring(0, 8).toUpperCase()}',
                style: TextStyle(color: Theme.of(context).colorScheme.outline)),
            const SizedBox(height: 8),
            const Text('We\'ll notify you as your order moves along.', textAlign: TextAlign.center),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: orderId))),
              child: const Text('View order'),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              child: const Text('Continue shopping'),
            ),
          ]),
        ),
      ),
    );
  }
}
