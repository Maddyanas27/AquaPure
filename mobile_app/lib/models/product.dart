import 'package:cloud_firestore/cloud_firestore.dart';

const productCategories = [
  'Purifiers',
  'Dispensers',
  'Pumps',
  'Filters',
  'Spares',
];

class Product {
  final String id;
  final String name;
  final String category;
  final String description;
  final int price; // retail price in rupees
  final int dealerPrice; // wholesale price in rupees
  final int minDealerQty;
  final String imageUrl;
  final int stock;
  final double rating;
  final Map<String, String> specs;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.dealerPrice,
    required this.minDealerQty,
    required this.imageUrl,
    required this.stock,
    required this.rating,
    required this.specs,
  });

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Product(
      id: doc.id,
      name: d['name'] as String? ?? '',
      category: d['category'] as String? ?? '',
      description: d['description'] as String? ?? '',
      price: (d['price'] as num? ?? 0).toInt(),
      dealerPrice: (d['dealerPrice'] as num? ?? 0).toInt(),
      minDealerQty: (d['minDealerQty'] as num? ?? 1).toInt(),
      imageUrl: d['imageUrl'] as String? ?? '',
      stock: (d['stock'] as num? ?? 0).toInt(),
      rating: (d['rating'] as num? ?? 0).toDouble(),
      specs: (d['specs'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, v.toString())),
    );
  }

  /// Price shown to the current user: wholesale for approved dealers.
  int priceFor({required bool dealer}) => dealer ? dealerPrice : price;

  /// Smallest quantity the current user may order of this product.
  int minQtyFor({required bool dealer}) => dealer ? minDealerQty : 1;

  bool get inStock => stock > 0;
}
