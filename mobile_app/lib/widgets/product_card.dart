import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import 'net_image.dart';
import 'price_tag.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.dealer,
    required this.onTap,
  });

  final Product product;
  final bool dealer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Hero(tag: 'product-${product.id}', child: NetImage(product.imageUrl)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600, height: 1.25),
                  ),
                  const SizedBox(height: 4),
                  Row(children: [
                    Icon(Icons.star_rounded, size: 16, color: Colors.amber.shade700),
                    Text(' ${product.rating.toStringAsFixed(1)}',
                        style: TextStyle(fontSize: 12, color: scheme.outline)),
                    if (!product.inStock) ...[
                      const Spacer(),
                      Text('Out of stock',
                          style: TextStyle(fontSize: 11, color: scheme.error)),
                    ],
                  ]),
                  const SizedBox(height: 4),
                  PriceTag(product: product, dealer: dealer),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
