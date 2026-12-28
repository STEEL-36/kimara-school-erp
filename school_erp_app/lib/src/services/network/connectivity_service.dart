import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lightweight connectivity probe — pings API health without new architecture.
class ConnectivityService {
  ConnectivityService();

  final _controller = StreamController<bool>.broadcast();
  bool _online = true;
  Timer? _timer;

  Stream<bool> watchOnline() async* {
    yield _online;
    yield* _controller.stream;
  }

  bool get isOnline => _online;

  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(_probeInterval, (_) => _probe());
    _probe();
  }

  Duration get _probeInterval => _online ? const Duration(seconds: 120) : const Duration(seconds: 5);

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }

  Future<void> _probe() async {
    if (kIsWeb) {
      try {
        final dio = Dio(
          BaseOptions(
            baseUrl: Uri.base.origin,
            connectTimeout: const Duration(seconds: 4),
            receiveTimeout: const Duration(seconds: 4),
          ),
        );
        final resp = await dio.get<dynamic>('/health');
        _setOnline(resp.statusCode != null && resp.statusCode! < 500);
      } catch (_) {
        _setOnline(false);
      }
      return;
    }
    try {
      _setOnline(true);
    } catch (_) {
      _setOnline(false);
    }
  }

  void reportApiFailure() => _setOnline(false);
  void reportApiSuccess() => _setOnline(true);

  void _setOnline(bool value) {
    if (_online == value) return;
    _online = value;
    _controller.add(value);
    if (_timer != null) {
      _timer!.cancel();
      _timer = Timer.periodic(_probeInterval, (_) => _probe());
    }
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  final service = ConnectivityService();
  service.start();
  ref.onDispose(service.dispose);
  return service;
});

final isOnlineProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.watchOnline();
});
