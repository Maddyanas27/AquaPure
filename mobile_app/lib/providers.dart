import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'models/app_user.dart';
import 'models/cart_item.dart';
import 'models/order.dart';
import 'models/product.dart';
import 'models/service_booking.dart';
import 'services/auth_service.dart';
import 'services/db.dart';
import 'services/push_service.dart';

// Services
final dbProvider = Provider((ref) => Db(FirebaseFirestore.instance));
final authServiceProvider =
    Provider((ref) => AuthService(FirebaseAuth.instance, FirebaseFirestore.instance));
final pushServiceProvider =
    Provider((ref) => PushService(FirebaseMessaging.instance, ref.watch(dbProvider)));

// Signed-in user
final authStateProvider =
    StreamProvider<User?>((ref) => ref.watch(authServiceProvider).authChanges());

final currentUserProvider = StreamProvider<AppUser?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(dbProvider).watchUser(uid);
});

/// True when the signed-in user should see wholesale prices.
final isDealerProvider = Provider<bool>(
    (ref) => ref.watch(currentUserProvider).value?.isApprovedDealer ?? false);

// Catalogue
final productsProvider =
    StreamProvider<List<Product>>((ref) => ref.watch(dbProvider).watchProducts());

// Orders and bookings of the signed-in user
final myOrdersProvider = StreamProvider<List<ShopOrder>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(dbProvider).watchOrders(uid);
});

final orderProvider = StreamProvider.family<ShopOrder, String>(
    (ref, id) => ref.watch(dbProvider).watchOrder(id));

final myBookingsProvider = StreamProvider<List<ServiceBooking>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(dbProvider).watchBookings(uid);
});

// Cart (kept on the device for this session)
class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    // Empty the cart when the signed-in account changes.
    ref.watch(authStateProvider.select((a) => a.value?.uid));
    return const [];
  }

  void add(Product product, int qty) {
    final i = state.indexWhere((c) => c.product.id == product.id);
    if (i == -1) {
      state = [...state, CartItem(product: product, qty: qty)];
    } else {
      setQty(product.id, state[i].qty + qty);
    }
  }

  void setQty(String productId, int qty) {
    if (qty <= 0) return remove(productId);
    state = [
      for (final c in state)
        if (c.product.id == productId) c.copyWith(qty: qty) else c,
    ];
  }

  void remove(String productId) =>
      state = state.where((c) => c.product.id != productId).toList();

  void clear() => state = const [];
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(CartNotifier.new);

final cartCountProvider =
    Provider<int>((ref) => ref.watch(cartProvider).fold(0, (s, c) => s + c.qty));

// Light / dark / follow phone
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
