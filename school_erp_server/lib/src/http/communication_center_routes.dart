import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/http/communication_center_sse.dart';
import 'package:school_erp_server/src/services/communication_center_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class CommunicationCenterRoutes {
  CommunicationCenterRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final CommunicationCenterService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/communication-center')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }

    final schoolId = tenant.activeSchoolId;

    if (path == '/api/v1/communication-center/audience-options' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.audienceOptions(schoolId: schoolId),
      );
      return true;
    }

    if (path == '/api/v1/communication-center/permissions' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, service.permissionsFor(tenant.activeRole));
      return true;
    }

    if (path == '/api/v1/communication-center/events' && method == 'GET') {
      await handleCommunicationCenterSse(
        request: request,
        service: service,
        tenant: tenant,
        schoolId: schoolId,
      );
      return true;
    }

    if (path == '/api/v1/communication-center/summary' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.summary(role: tenant.activeRole, userId: tenant.userId, schoolId: schoolId),
      );
      return true;
    }

    if (path == '/api/v1/communication-center/inbox' && method == 'GET') {
      final category = request.uri.queryParameters['category'];
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.inboxFor(
            role: tenant.activeRole,
            userId: tenant.userId,
            schoolId: schoolId,
            category: category == 'all' ? null : category,
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/communication-center/approvals' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.approvalsFor(role: tenant.activeRole, schoolId: schoolId)},
      );
      return true;
    }

    if (path == '/api/v1/communication-center/audit' && method == 'GET') {
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          {
            'items': await service.auditLog(
              role: tenant.activeRole,
              schoolId: schoolId,
              limit: int.tryParse(request.uri.queryParameters['limit'] ?? '100') ?? 100,
            ),
          },
        );
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
      }
      return true;
    }

    if (path == '/api/v1/communication-center/announcements' && method == 'POST') {
      try {
        final body = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.created,
          await service.publishAnnouncement(
            userId: tenant.userId,
            role: tenant.activeRole,
            schoolId: schoolId,
            body: body,
          ),
        );
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    if (path == '/api/v1/communication-center/messages' && method == 'POST') {
      try {
        final body = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.created,
          await service.sendMessage(
            userId: tenant.userId,
            role: tenant.activeRole,
            schoolId: schoolId,
            body: body,
          ),
        );
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    if (path == '/api/v1/communication-center/emergency' && method == 'POST') {
      try {
        final body = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.created,
          await service.broadcastEmergency(
            userId: tenant.userId,
            role: tenant.activeRole,
            schoolId: schoolId,
            body: body,
          ),
        );
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    final itemMatch = RegExp(r'^/api/v1/communication-center/items/([^/]+)/(read|acknowledge)$').firstMatch(path);
    if (itemMatch != null) {
      final itemId = itemMatch.group(1)!;
      final action = itemMatch.group(2)!;
      if (method != 'POST') {
        writeJson(request.response, HttpStatus.methodNotAllowed, {'error': 'Method not allowed'});
        return true;
      }
      try {
        if (action == 'read') {
          writeJson(
            request.response,
            HttpStatus.ok,
            await service.markRead(
              userId: tenant.userId,
              role: tenant.activeRole,
              itemId: itemId,
              schoolId: schoolId,
            ),
          );
        } else {
          writeJson(
            request.response,
            HttpStatus.ok,
            await service.acknowledgeEmergency(
              userId: tenant.userId,
              role: tenant.activeRole,
              itemId: itemId,
              schoolId: schoolId,
            ),
          );
        }
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final bytes = await request.toList();
    if (bytes.isEmpty) return {};
    return jsonDecode(utf8.decode(bytes.expand((e) => e).toList())) as Map<String, dynamic>;
  }
}
