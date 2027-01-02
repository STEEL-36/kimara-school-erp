import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/rodsms_client.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';

typedef AuditRecorder = Future<void> Function({
  required String actorUserId,
  required String actorRole,
  required String action,
  required String resourceType,
  String? resourceId,
  String? schoolId,
  Map<String, dynamic>? beforeData,
  Map<String, dynamic>? afterData,
  Map<String, dynamic>? metadata,
});

/// Backend-only RodSMS v1 endpoints (API keys stay exclusively in server env).
class SmsRoutes {
  SmsRoutes({
    required this.resolveTenant,
    required this.getDelivery,
    required this.writeJson,
    required this.recordAudit,
  });

  final ResolveTenant resolveTenant;
  final MessageDeliveryService? Function() getDelivery;
  final WriteJson writeJson;
  final AuditRecorder recordAudit;

  static const _readRoles = <ErpRole>{
    ErpRole.superAdmin,
    ErpRole.administration,
    ErpRole.headmaster,
    ErpRole.headmasterLower,
    ErpRole.headmasterSecondary,
    ErpRole.schoolDirector,
    ErpRole.institutionDirector,
    ErpRole.chiefAccountant,
  };

  static const _sendRoles = <ErpRole>{
    ..._readRoles,
    ErpRole.disciplineOfficer,
    ErpRole.schoolSecretary,
    ErpRole.headBoarding,
    ErpRole.headDriver,
  };

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/sms')) return false;

    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }

    final delivery = getDelivery();
    if (delivery == null) {
      writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'SMS delivery service not initialized'});
      return true;
    }

    final method = request.method.toUpperCase();
    final rodSms = delivery.rodSms;

    if (path == '/api/v1/sms/balance' && method == 'GET') {
      if (!_readRoles.contains(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Leadership or Chief Accountant role required'});
        return true;
      }
      if (!rodSms.config.isConfigured) {
        writeJson(request.response, HttpStatus.serviceUnavailable, {
          'configured': false,
          'error': 'RODSMS_API_KEY is not configured',
        });
        return true;
      }
      try {
        final balance = await rodSms.getBalance(requestId: request.headers.value('X-Request-ID'));
        writeJson(request.response, HttpStatus.ok, {'configured': true, ...balance.toJson()});
      } on RodSmsException catch (e) {
        _writeRodSmsError(request.response, e);
      }
      return true;
    }

    if (path == '/api/v1/sms/sender-ids' && method == 'GET') {
      if (!_readRoles.contains(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Leadership or Chief Accountant role required'});
        return true;
      }
      if (!rodSms.config.isConfigured) {
        writeJson(request.response, HttpStatus.serviceUnavailable, {
          'configured': false,
          'error': 'RODSMS_API_KEY is not configured',
        });
        return true;
      }
      try {
        final list = await rodSms.listSenderIds(requestId: request.headers.value('X-Request-ID'));
        writeJson(request.response, HttpStatus.ok, {
          'items': list.map((e) => e.toJson()).toList(),
        });
      } on RodSmsException catch (e) {
        _writeRodSmsError(request.response, e);
      }
      return true;
    }

    final msgMatch = RegExp(r'^/api/v1/sms/messages/([^/]+)$').firstMatch(path);
    if (msgMatch != null && method == 'GET') {
      if (!_readRoles.contains(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final status = await rodSms.getMessageStatus(
          msgMatch.group(1)!,
          requestId: request.headers.value('X-Request-ID'),
        );
        writeJson(request.response, HttpStatus.ok, status.toJson());
      } on RodSmsException catch (e) {
        _writeRodSmsError(request.response, e);
      }
      return true;
    }

    final campMatch = RegExp(r'^/api/v1/sms/campaigns/([^/]+)$').firstMatch(path);
    if (campMatch != null && method == 'GET') {
      if (!_readRoles.contains(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final status = await rodSms.getCampaignStatus(
          campMatch.group(1)!,
          requestId: request.headers.value('X-Request-ID'),
        );
        writeJson(request.response, HttpStatus.ok, status);
      } on RodSmsException catch (e) {
        _writeRodSmsError(request.response, e);
      }
      return true;
    }

    final cancelMatch = RegExp(r'^/api/v1/sms/campaigns/([^/]+)/cancel$').firstMatch(path);
    if (cancelMatch != null && method == 'POST') {
      if (!_readRoles.contains(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Leadership or Chief Accountant role required'});
        return true;
      }
      final body = await _readBody(request);
      try {
        final result = await rodSms.cancelCampaign(
          cancelMatch.group(1)!,
          idempotencyKey: body['idempotencyKey']?.toString(),
          requestId: request.headers.value('X-Request-ID'),
        );
        await recordAudit(
          actorUserId: tenant.userId,
          actorRole: tenant.activeRole.name,
          action: 'SMS_CAMPAIGN_CANCEL',
          resourceType: 'sms_campaign',
          resourceId: result.id,
          schoolId: tenant.activeSchoolId,
          afterData: result.toJson(),
        );
        writeJson(request.response, HttpStatus.ok, result.toJson());
      } on RodSmsException catch (e) {
        _writeRodSmsError(request.response, e);
      }
      return true;
    }

    if (path == '/api/v1/sms/send' && method == 'POST') {
      if (!_sendRoles.contains(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role to dispatch SMS'});
        return true;
      }
      final body = await _readBody(request);
      final message = (body['message'] as String? ?? '').trim();
      final recipient = (body['recipient'] as String? ?? '').trim();
      final recipients = (body['recipients'] as List<dynamic>? ?? const [])
          .map((e) => '$e'.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (message.isEmpty || (recipient.isEmpty && recipients.isEmpty)) {
        writeJson(request.response, HttpStatus.badRequest, {
          'error': 'message and recipient (or recipients) are required',
        });
        return true;
      }
      final smsType = (body['smsType'] as String? ?? 'transactional').trim();
      final senderId = body['senderId']?.toString().trim();
      final scheduledAt = body['scheduledAt']?.toString().trim();
      final idempotencyKey = (body['idempotencyKey'] ?? request.headers.value('Idempotency-Key'))?.toString();

      try {
        final Map<String, dynamic> result;
        if (recipients.isNotEmpty) {
          result = await delivery.sendBulkSms(
            schoolId: tenant.activeSchoolId,
            recipients: recipients,
            message: message,
            senderId: senderId,
            smsType: smsType,
            scheduledAt: scheduledAt,
            idempotencyKey: idempotencyKey,
          );
        } else {
          result = await delivery.send(
            schoolId: tenant.activeSchoolId,
            channel: 'SMS',
            recipient: recipient,
            subject: body['subject'] as String? ?? 'School SMS',
            body: message,
            data: {
              'smsType': smsType,
              if (senderId != null && senderId.isNotEmpty) 'senderId': senderId,
              if (scheduledAt != null && scheduledAt.isNotEmpty) 'scheduledAt': scheduledAt,
              if (idempotencyKey != null && idempotencyKey.isNotEmpty) 'idempotencyKey': idempotencyKey,
            },
          );
        }
        await recordAudit(
          actorUserId: tenant.userId,
          actorRole: tenant.activeRole.name,
          action: recipients.isNotEmpty ? 'SMS_BULK_SEND' : 'SMS_SEND',
          resourceType: 'sms',
          schoolId: tenant.activeSchoolId,
          afterData: result,
        );
        final httpStatus = result['status'] == 'FAILED'
            ? HttpStatus.badGateway
            : (result['provider'] == 'rodsms' ? HttpStatus.accepted : HttpStatus.ok);
        writeJson(request.response, httpStatus, result);
      } on RodSmsException catch (e) {
        _writeRodSmsError(request.response, e);
      }
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  void _writeRodSmsError(HttpResponse response, RodSmsException e) {
    writeJson(response, e.statusCode, {
      'error': e.message,
      'code': e.code,
      'actionHint': e.actionHint,
      if (e.requestId != null) 'requestId': e.requestId,
      if (e.fields != null) 'fields': e.fields,
    });
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.trim().isEmpty) return const {};
    final decoded = jsonDecode(raw);
    return decoded is Map ? Map<String, dynamic>.from(decoded) : const {};
  }
}
