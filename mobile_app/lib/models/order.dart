import 'package:cloud_firestore/cloud_firestore.dart';

const orderStatuses = ['placed', 'confirmed', 'shipped', 'delivered'];

class OrderLine {
  final String productId;
  final String name;
  final String imageUrl;
  final int unitPrice;
  final int qty;

  const OrderLine({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.unitPrice,
    required this.qty,
  });

  factory OrderLine.fromMap(Map<String, dynamic> m) => OrderLine(
        productId: m['productId'] as String? ?? '',
        name: m['name'] as String? ?? '',
        imageUrl: m['imageUrl'] as String? ?? '',
        unitPrice: (m['unitPrice'] as num? ?? 0).toInt(),
        qty: (m['qty'] as num? ?? 0).toInt(),
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'unitPrice': unitPrice,
        'qty': qty,
      };
}

class ShopOrder {
  final String id;
  final String userId;
  final String orderType; // retail | bulk
  final List<OrderLine> items;
  final int total;
  final String status; // placed | confirmed | shipped | delivered | cancelled
  final String address;
  final String phone;
  final String paymentId;
  final DateTime? createdAt;

  const ShopOrder({
    required this.id,
    required this.userId,
    required this.orderType,
    required this.items,
    required this.total,
    required this.status,
    required this.address,
    required this.phone,
    required this.paymentId,
    required this.createdAt,
  });

  factory ShopOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ShopOrder(
      id: doc.id,
      userId: d['userId'] as String? ?? '',
      orderType: d['orderType'] as String? ?? 'retail',
      items: (d['items'] as List<dynamic>? ?? [])
          .map((e) => OrderLine.fromMap(e as Map<String, dynamic>))
          .toList(),
      total: (d['total'] as num? ?? 0).toInt(),
      status: d['status'] as String? ?? 'placed',
      address: d['address'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      paymentId: d['paymentId'] as String? ?? '',
      createdAt: (d['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  int get itemCount => items.fold(0, (s, i) => s + i.qty);
}
