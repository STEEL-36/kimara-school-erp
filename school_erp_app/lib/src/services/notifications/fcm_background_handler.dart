import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Background / terminated FCM handler (must be top-level).
@pragma('vm:entry-point')
Future<void> fcmBackgroundMessageHandler(RemoteMessage message) async {
  if (kDebugMode) {
    debugPrint('FCM background: ${message.messageId} ${message.notification?.title}');
  }
}
