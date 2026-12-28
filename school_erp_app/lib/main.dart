import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:school_erp_app/src/app.dart';
import 'package:school_erp_app/src/config/router/app_router.dart';
import 'package:school_erp_app/src/features/authentication/presentation/session_bootstrap.dart';
import 'package:school_erp_app/src/services/notifications/deep_link_service.dart';
import 'package:school_erp_app/src/services/notifications/fcm_background_handler.dart';
import 'package:school_erp_app/src/services/notifications/push_notification_service.dart';
import 'package:app_links/app_links.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb) {
    FirebaseMessaging.onBackgroundMessage(fcmBackgroundMessageHandler);
  }
  usePathUrlStrategy();

  if (kIsWeb) {
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'School ERP failed to render:\n${details.exceptionAsString()}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  };

  runApp(
    const ProviderScope(
      child: SessionBootstrap(child: _NativeBootstrap(child: SchoolErpApp())),
    ),
  );
}

class _NativeBootstrap extends ConsumerStatefulWidget {
  const _NativeBootstrap({required this.child});
  final Widget child;

  @override
  ConsumerState<_NativeBootstrap> createState() => _NativeBootstrapState();
}

class _NativeBootstrapState extends ConsumerState<_NativeBootstrap> {
  @override
  void initState() {
    super.initState();
    if (kIsWeb) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.watch(pushNotificationServiceProvider);
      final router = ref.read(appRouterProvider);
      await DeepLinkService(AppLinks()).bootstrap(router);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
