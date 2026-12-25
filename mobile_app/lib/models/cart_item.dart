import 'product.dart';

class CartItem {
  final Product product;
  final int qty;

  const CartItem({required this.product, required this.qty});

  CartItem copyWith({int? qty}) => CartItem(product: product, qty: qty ?? this.qty);

  int lineTotal({required bool dealer}) => product.priceFor(dealer: dealer) * qty;
}

int cartTotal(List<CartItem> items, {required bool dealer}) =>
    items.fold(0, (sum, i) => sum + i.lineTotal(dealer: dealer));

/// Items whose quantity is below the dealer minimum.
List<CartItem> belowDealerMinimum(List<CartItem> items) =>
    items.where((i) => i.qty < i.product.minDealerQty).toList();
