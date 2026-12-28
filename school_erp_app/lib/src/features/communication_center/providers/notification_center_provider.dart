import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_provider.dart';
import 'package:school_erp_app/src/services/notifications/notification_sse_client.dart';
import 'package:school_erp_app/src/services/notifications/realtime_ws_client.dart';

/// Live notifications via WebSocket (Web) / SSE (native) with 60s polling fallback.
class NotificationCenterState {
  const NotificationCenterState({
    this.unread = 0,
    this.approvals = 0,
    this.emergencies = 0,
    this.items = const [],
    this.loading = true,
    this.liveConnected = false,
  });

  final int unread;
  final int approvals;
  final int emergencies;
  final List<Map<String, dynamic>> items;
  final bool loading;
  final bool liveConnected;

  int get badgeCount => unread + approvals;
}

class NotificationCenterNotifier extends StateNotifier<NotificationCenterState> {
  NotificationCenterNotifier(this._ref) : super(const NotificationCenterState()) {
    _poll();
    _fallbackTimer = Timer.periodic(const Duration(seconds: 60), (_) => _poll());
    if (kIsWeb) {
      _ref.listen(realtimeWsEventsProvider, (_, next) {
        if (next.hasValue) _poll();
      });
    } else {
      _connectSse();
    }
  }

  final Ref _ref;
  Timer? _fallbackTimer;
  StreamSubscription<Map<String, dynamic>>? _sseSub;
  NotificationSseClient? _sseClient;

  Future<void> _poll() async {
    if (_ref.read(authSessionProvider) == null) return;
    try {
      final summary = await _ref.read(communicationCenterSummaryProvider.future);
      final stats = summary['stats'] as Map<String, dynamic>? ?? {};
      final inbox = await _ref.read(communicationCenterInboxProvider(null).future);
      final unreadItems = inbox.where((i) => i['read'] != true && i['status'] != 'READ').take(20).toList();

      state = NotificationCenterState(
        unread: (stats['unread'] as num?)?.toInt() ?? unreadItems.length,
        approvals: (stats['approvals'] as num?)?.toInt() ?? 0,
        emergencies: (stats['emergencies'] as num?)?.toInt() ?? 0,
        items: unreadItems,
        loading: false,
        liveConnected: state.liveConnected,
      );
    } catch (_) {
      state = NotificationCenterState(loading: false, liveConnected: state.liveConnected);
    }
  }

  void _connectSse() {
    _sseClient?.dispose();
    _sseSub?.cancel();
    final client = _ref.read(notificationSseClientProvider);
    if (client == null) return;
    _sseClient = client;
    _sseSub = client.connect().listen((event) {
      final summary = event['summary'] as Map<String, dynamic>? ?? {};
      final stats = summary['stats'] as Map<String, dynamic>? ?? {};
      final unreadItems = (event['unreadItems'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      state = NotificationCenterState(
        unread: (stats['unread'] as num?)?.toInt() ?? unreadItems.length,
        approvals: (stats['approvals'] as num?)?.toInt() ?? 0,
        emergencies: (stats['emergencies'] as num?)?.toInt() ?? 0,
        items: unreadItems,
        loading: false,
        liveConnected: true,
      );
    }, onError: (_) {
      state = NotificationCenterState(
        unread: state.unread,
        approvals: state.approvals,
        emergencies: state.emergencies,
        items: state.items,
        loading: false,
        liveConnected: false,
      );
    });
  }

  Future<void> refresh() => _poll();

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _sseSub?.cancel();
    _sseClient?.dispose();
    super.dispose();
  }
}

final notificationCenterProvider =
    StateNotifierProvider<NotificationCenterNotifier, NotificationCenterState>(
  (ref) => NotificationCenterNotifier(ref),
);
