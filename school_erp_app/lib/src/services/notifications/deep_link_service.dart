import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

/// Deep links: `delloerp://app/login` and `https://erp.dello.tz/login`
class DeepLinkService {
  DeepLinkService(this._appLinks);

  final AppLinks _appLinks;
  bool _listening = false;

  static const supportedPaths = ['/login', '/parent', '/communication-center', '/executive'];

  Future<void> bootstrap(GoRouter router) async {
    if (_listening) return;
    _listening = true;
    try {
      final initial = await _appLinks.getInitialLink().timeout(const Duration(seconds: 2));
      if (initial != null) _navigate(router, initial);
      _appLinks.uriLinkStream.listen((uri) => _navigate(router, uri));
    } catch (e) {
      if (kDebugMode) debugPrint('Deep links unavailable: $e');
    }
  }

  void _navigate(GoRouter router, Uri uri) {
    final path = pathFromUri(uri);
    if (path == null) return;
    router.go(path);
  }

  static String? pathFromUri(Uri uri) {
    if (uri.scheme == 'delloerp' && uri.host == 'app') {
      final path = uri.path.isEmpty ? '/' : uri.path;
      return supportedPaths.any((p) => path == p || path.startsWith('$p/')) ? path : null;
    }
    if (uri.scheme == 'https' && uri.host == 'erp.dello.tz') {
      final path = uri.path.isEmpty ? '/' : uri.path;
      return supportedPaths.any((p) => path == p || path.startsWith('$p/')) ? path : null;
    }
    return null;
  }
}
