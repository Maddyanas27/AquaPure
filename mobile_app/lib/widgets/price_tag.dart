import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../utils/format.dart';

/// Retail price, or for dealers the wholesale price with retail struck through.
class PriceTag extends StatelessWidget {
  const PriceTag({super.key, required this.product, required this.dealer, this.large = false});

  final Product product;
  final bool dealer;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final main = TextStyle(
      fontSize: large ? 26 : 16,
      fontWeight: FontWeight.w800,
      color: scheme.primary,
    );
    if (!dealer) return Text(rupees(product.price), style: main);
    final off = ((1 - product.dealerPrice / product.price) * 100).round();
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: [
        Text(rupees(product.dealerPrice), style: main),
        Text(
          rupees(product.price),
          style: TextStyle(
            fontSize: large ? 15 : 12,
            color: scheme.outline,
            decoration: TextDecoration.lineThrough,
          ),
        ),
        if (off > 0)
          Text('$off% off',
              style: TextStyle(
                fontSize: large ? 14 : 11,
                fontWeight: FontWeight.w700,
                color: Colors.green.shade700,
              )),
      ],
    );
  }
}
