import 'package:aquapure/models/cart_item.dart';
import 'package:aquapure/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

Product _product({int price = 10000, int dealerPrice = 7500, int minDealerQty = 5}) => Product(
      id: 'p1',
      name: 'AquaPure RO+UV 8L',
      category: 'Purifiers',
      description: '',
      price: price,
      dealerPrice: dealerPrice,
      minDealerQty: minDealerQty,
      imageUrl: '',
      stock: 100,
      rating: 4.5,
      specs: const {},
    );

void main() {
  test('customers pay retail, approved dealers pay wholesale', () {
    final p = _product();
    expect(p.priceFor(dealer: false), 10000);
    expect(p.priceFor(dealer: true), 7500);
  });

  test('minimum quantity is 1 for customers and per-product for dealers', () {
    final p = _product(minDealerQty: 5);
    expect(p.minQtyFor(dealer: false), 1);
    expect(p.minQtyFor(dealer: true), 5);
  });

  test('cart total uses the price for the user type', () {
    final items = [CartItem(product: _product(), qty: 6)];
    expect(cartTotal(items, dealer: false), 60000);
    expect(cartTotal(items, dealer: true), 45000);
  });

  test('flags dealer lines below the minimum quantity', () {
    final items = [
      CartItem(product: _product(minDealerQty: 5), qty: 3),
      CartItem(product: _product(minDealerQty: 2), qty: 2),
    ];
    expect(belowDealerMinimum(items).length, 1);
    expect(belowDealerMinimum(items).single.qty, 3);
  });
}
