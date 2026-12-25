import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';

import 'db.dart';

/// Shows foreground pushes as a snackbar; the OS shows them in the background.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  // Notification messages are displayed by Android itself; nothing to do.
}

class PushService {
  PushService(this._messaging, this._db);

  final FirebaseMessaging _messaging;
  final Db _db;
  bool _listening = false;

  /// Asks for permission, stores this device's token on the user,
  /// and subscribes to the 'all' topic for offers.
  Future<void> register(String uid) async {
    try {
      await _messaging.requestPermission();
      // Classic FCM tokens: the newer register()/onRegistered sends by
      // installation ID, which is opt-in and not what the admin panel targets.
      // ignore: deprecated_member_use
      final token = await _messaging.getToken();
      if (token != null) await _db.saveFcmToken(uid, token);
      // ignore: deprecated_member_use
      _messaging.onTokenRefresh.listen((t) => _db.saveFcmToken(uid, t));
      await _messaging.subscribeToTopic('all');
    } catch (e) {
      debugPrint('Push registration failed: $e');
    }

    if (_listening) return;
    _listening = true;
    FirebaseMessaging.onMessage.listen((m) {
      final n = m.notification;
      if (n == null) return;
      scaffoldMessengerKey.currentState?.showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text([n.title, n.body].whereType<String>().join('\n')),
      ));
    });
  }
}
