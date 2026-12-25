import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/product.dart';
import '../providers.dart';
import '../widgets/net_image.dart';
import '../widgets/price_tag.dart';
import '../widgets/qty_stepper.dart';
import 'image_viewer_screen.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  ConsumerState<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  late int _qty;

  @override
  void initState() {
    super.initState();
    _qty = widget.product.minQtyFor(dealer: ref.read(isDealerProvider));
  }

  void _addToCart() {
    final p = widget.product;
    ref.read(cartProvider.notifier).add(p, _qty);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Added $_qty × ${p.name} to cart'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final dealer = ref.watch(isDealerProvider);
    final minQty = p.minQtyFor(dealer: dealer);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 340,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            background: GestureDetector(
              onTap: () => Navigator.of(context).push(PageRouteBuilder(
                opaque: false,
                barrierColor: Colors.black,
                pageBuilder: (_, _, _) =>
                    ImageViewerScreen(url: p.imageUrl, heroTag: 'product-${p.id}'),
              )),
              child: Stack(fit: StackFit.expand, children: [
                Hero(tag: 'product-${p.id}', child: NetImage(p.imageUrl)),
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                        color: Colors.black45, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.zoom_in, color: Colors.white, size: 20),
                  ),
                ),
              ]),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList.list(children: [
            Text(p.category.toUpperCase(),
                style: TextStyle(
                    color: scheme.primary, fontWeight: FontWeight.w700, letterSpacing: 1.2, fontSize: 12)),
            const SizedBox(height: 6),
            Text(p.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.star_rounded, color: Colors.amber.shade700),
              Text(' ${p.rating.toStringAsFixed(1)}  ·  '),
              Text(p.inStock ? '${p.stock} in stock' : 'Out of stock',
                  style: TextStyle(color: p.inStock ? Colors.green.shade700 : scheme.error)),
            ]),
            const SizedBox(height: 14),
            PriceTag(product: p, dealer: dealer, large: true),
            if (dealer)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('Wholesale price · minimum order $minQty units',
                    style: TextStyle(color: scheme.outline)),
              ),
            const SizedBox(height: 20),
            Text(p.description, style: const TextStyle(height: 1.5)),
            if (p.specs.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Specifications', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Column(children: [
                  for (final e in p.specs.entries)
                    ListTile(
                      dense: true,
                      title: Text(e.key, style: TextStyle(color: scheme.outline)),
                      trailing: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 200),
                        child: Text(e.value,
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ),
                ]),
              ),
            ],
            const SizedBox(height: 100),
          ]),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(children: [
            QtyStepper(
              qty: _qty,
              min: minQty,
              max: p.stock < minQty ? minQty : p.stock,
              onChanged: (q) => setState(() => _qty = q),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: p.stock >= minQty ? _addToCart : null,
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(p.stock >= minQty ? 'Add to cart' : 'Out of stock'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
