import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/services/communication_center_service.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

/// Server-Sent Events stream for live notification badge updates.
Future<void> handleCommunicationCenterSse({
  required HttpRequest request,
  required CommunicationCenterService service,
  required TenantContext tenant,
  required String schoolId,
}) async {
  final response = request.response;
  response.headers
    ..contentType = ContentType('text', 'event-stream', charset: 'utf-8')
    ..set('Cache-Control', 'no-cache')
    ..set('Connection', 'keep-alive')
    ..set('X-Accel-Buffering', 'no');

  var lastPayload = '';
  final timer = Timer.periodic(const Duration(seconds: 5), (_) async {
    if (response.connectionInfo == null) return;
    try {
      final summary = await service.summary(
        role: tenant.activeRole,
        userId: tenant.userId,
        schoolId: schoolId,
      );
      final inbox = await service.inboxFor(
        role: tenant.activeRole,
        userId: tenant.userId,
        schoolId: schoolId,
      );
      final unread = inbox.where((i) => i['read'] != true && i['status'] != 'READ').take(20).toList();
      final payload = jsonEncode({
        'type': 'notification_update',
        'summary': summary,
        'unreadItems': unread,
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      });
      if (payload != lastPayload) {
        response.write('data: $payload\n\n');
        await response.flush();
        lastPayload = payload;
      } else {
        response.write(': keepalive\n\n');
        await response.flush();
      }
    } catch (_) {
      response.write('event: error\ndata: {"message":"stream_error"}\n\n');
      await response.flush();
    }
  });

  await response.done;
  timer.cancel();
}
