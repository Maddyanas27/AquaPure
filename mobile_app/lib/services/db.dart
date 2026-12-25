import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/service_booking.dart';

class Db {
  Db(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _products => _db.collection('products');
  CollectionReference<Map<String, dynamic>> get _orders => _db.collection('orders');
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('serviceBookings');

  Stream<AppUser?> watchUser(String uid) => _users
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? AppUser.fromDoc(s) : null);

  Future<void> updateProfile(
    String uid, {
    required String name,
    required String phone,
    required String address,
  }) =>
      _users.doc(uid).update({
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
      });

  Future<void> saveFcmToken(String uid, String token) =>
      _users.doc(uid).set({'fcmToken': token}, SetOptions(merge: true));

  Stream<List<Product>> watchProducts() => _products
      .where('active', isEqualTo: true)
      .snapshots()
      .map((q) => q.docs.map(Product.fromDoc).toList()
        ..sort((a, b) => a.name.compareTo(b.name)));

  // Orders and bookings are filtered by user only and sorted on the phone,
  // so Firestore needs no composite index.
  Stream<List<ShopOrder>> watchOrders(String uid) => _orders
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((q) => q.docs.map(ShopOrder.fromDoc).toList()
        ..sort((a, b) => _newestFirst(a.createdAt, b.createdAt)));

  Stream<ShopOrder> watchOrder(String id) =>
      _orders.doc(id).snapshots().map(ShopOrder.fromDoc);

  Future<String> placeOrder({
    required AppUser user,
    required List<CartItem> items,
    required String address,
    required String phone,
    required String paymentId,
  }) async {
    final dealer = user.isApprovedDealer;
    final ref = await _orders.add({
      'userId': user.uid,
      'userName': user.name,
      'userEmail': user.email,
      'role': user.role,
      'orderType': dealer ? 'bulk' : 'retail',
      'businessName': user.businessName,
      'items': items
          .map((i) => OrderLine(
                productId: i.product.id,
                name: i.product.name,
                imageUrl: i.product.imageUrl,
                unitPrice: i.product.priceFor(dealer: dealer),
                qty: i.qty,
              ).toMap())
          .toList(),
      'total': cartTotal(items, dealer: dealer),
      'address': address.trim(),
      'phone': phone.trim(),
      'paymentMethod': 'razorpay',
      'paymentStatus': 'paid',
      'paymentId': paymentId,
      'status': 'placed',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return ref.id;
  }

  Stream<List<ServiceBooking>> watchBookings(String uid) => _bookings
      .where('userId', isEqualTo: uid)
      .snapshots()
      .map((q) => q.docs.map(ServiceBooking.fromDoc).toList()
        ..sort((a, b) => _newestFirst(a.createdAt, b.createdAt)));

  Future<void> createBooking({
    required AppUser user,
    required String type,
    required String productName,
    required String description,
    required DateTime preferredDate,
    required String timeSlot,
    required String address,
    required String phone,
    double? lat,
    double? lng,
  }) =>
      _bookings.add({
        'userId': user.uid,
        'userName': user.name,
        'phone': phone.trim(),
        'type': type,
        'productName': productName.trim(),
        'description': description.trim(),
        'preferredDate': Timestamp.fromDate(preferredDate),
        'timeSlot': timeSlot,
        'address': address.trim(),
        'lat': lat,
        'lng': lng,
        'status': 'open',
        'technician': null,
        'createdAt': FieldValue.serverTimestamp(),
      });

  Future<void> cancelBooking(String id) =>
      _bookings.doc(id).update({'status': 'cancelled'});
}

/// Newest first; a just-written doc has no server time yet, so it goes on top.
int _newestFirst(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return -1;
  if (b == null) return 1;
  return b.compareTo(a);
}
