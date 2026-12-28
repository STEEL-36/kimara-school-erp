import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/firebase_options.dart';
import 'package:school_erp_app/src/config/router/app_router.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/services/notifications/fcm_background_handler.dart';

/// FCM push — school + role topics; foreground, background, and terminated handling.
class PushNotificationService {
  PushNotificationService._();
  static final instance = PushNotificationService._();
  factory PushNotificationService() => instance;

  bool _initialized = false;
  final _localNotifications = FlutterLocalNotificationsPlugin();
  GoRouter? _router;

  static const _androidChannel = AndroidNotificationChannel(
    'dello_erp_alerts',
    'School ERP Alerts',
    description: 'Finance, attendance, workflow, and parent notifications',
    importance: Importance.high,
  );

  Future<void> initialize({GoRouter? router}) async {
    if (_initialized) return;
    _router = router;
    if (!DefaultFirebaseOptions.isConfigured) {
      if (kDebugMode) debugPrint('FCM skipped — run flutterfire configure');
      return;
    }
    try {
      await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
      FirebaseMessaging.onBackgroundMessage(fcmBackgroundMessageHandler);

      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(alert: true, badge: true, sound: true);
      await _initLocalNotifications();
      await _ensureAndroidChannel();

      FirebaseMessaging.onMessage.listen(_onForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_onNotificationOpened);
      final initial = await messaging.getInitialMessage();
      if (initial != null) _onNotificationOpened(initial);

      _initialized = true;
    } catch (e) {
      if (kDebugMode) debugPrint('FCM init failed: $e');
    }
  }

  Future<void> _initLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _localNotifications.initialize(
      const InitializationSettings(android: android, iOS: ios),
      onDidReceiveNotificationResponse: (details) {
        final route = details.payload;
        if (route != null && route.isNotEmpty) _router?.go(route);
      },
    );
  }

  Future<void> _ensureAndroidChannel() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);
  }

  void _onForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    final route = message.data['route'] as String? ?? '/communication-center';
    if (notification == null) return;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel.id,
            _androidChannel.name,
            channelDescription: _androidChannel.description,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: route,
      );
    } else if (kDebugMode) {
      debugPrint('FCM foreground: ${notification.title}');
    }
  }

  void _onNotificationOpened(RemoteMessage message) {
    final route = message.data['route'] as String? ?? '/communication-center';
    _router?.go(route);
  }

  Future<void> syncTopics({
    required String? schoolId,
    required List<String> roleCodes,
  }) async {
    if (!_initialized) return;
    try {
      final messaging = FirebaseMessaging.instance;
      if (schoolId != null && schoolId.isNotEmpty) {
        await messaging.subscribeToTopic('school_$schoolId');
      }
      for (final role in roleCodes) {
        if (role.isEmpty) continue;
        await messaging.subscribeToTopic('role_$role');
      }
    } catch (e) {
      if (kDebugMode) debugPrint('FCM topic sync failed: $e');
    }
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  final service = PushNotificationService.instance;
  final router = ref.watch(appRouterProvider);
  service.initialize(router: router);
  ref.listen(authSessionProvider, (prev, next) {
    if (next != null) {
      service.syncTopics(
        schoolId: next.activeSchoolId,
        roleCodes: [
          next.activeRoleCode,
          ...next.roles.map((r) => r.name),
        ].where((c) => c.isNotEmpty).toSet().toList(),
      );
    }
  });
  return service;
});
