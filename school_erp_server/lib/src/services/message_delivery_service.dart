import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:mailer/mailer.dart' as mailer;
import 'package:mailer/smtp_server.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';

typedef HttpJsonPost = Future<({int statusCode, String body})> Function(
  Uri uri,
  Map<String, String> headers,
  Map<String, dynamic> payload,
);

/// Stores registered FCM device tokens per user and tenant.
class PushDeviceTokenStore {
  PushDeviceTokenStore({MysqlDatabase? db}) : _db = db;

  final MysqlDatabase? _db;
  final Map<String, Set<String>> _memoryTokens = {};

  Future<void> register({
    required String schoolId,
    required String userId,
    required String token,
    String platform = 'unknown',
  }) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    _memoryTokens.putIfAbsent('$schoolId:$userId', () => <String>{}).add(trimmed);
    if (_db != null) {
      final conn = await _db.connection();
      await conn.execute(
        '''
        INSERT INTO push_device_tokens (school_id, user_id, device_token, platform, updated_at)
        VALUES (:schoolId, :userId, :token, :platform, NOW())
        ON DUPLICATE KEY UPDATE platform = VALUES(platform), updated_at = NOW()
        ''',
        {'schoolId': schoolId, 'userId': userId, 'token': trimmed, 'platform': platform},
      );
    }
  }

  Future<List<String>> tokensForUser(String schoolId, String userId) async {
    if (_db != null) {
      final conn = await _db.connection();
      final res = await conn.execute(
        'SELECT device_token FROM push_device_tokens WHERE school_id = :schoolId AND user_id = :userId',
        {'schoolId': schoolId, 'userId': userId},
      );
      return res.rows.map((r) => r.assoc()['device_token'] ?? '').where((t) => t.isNotEmpty).toList();
    }
    return (_memoryTokens['$schoolId:$userId'] ?? const <String>{}).toList();
  }

  Future<void> unregister(String schoolId, String userId, String token) async {
    _memoryTokens['$schoolId:$userId']?.remove(token.trim());
    if (_db != null) {
      final conn = await _db.connection();
      await conn.execute(
        'DELETE FROM push_device_tokens WHERE school_id = :schoolId AND user_id = :userId AND device_token = :token',
        {'schoolId': schoolId, 'userId': userId, 'token': token.trim()},
      );
    }
  }
}

/// Delivers outbound messages (SMTP email, SMS HTTP API, FCM push) with audit trail in `message_deliveries`.
class MessageDeliveryService {
  MessageDeliveryService(
    this._env, {
    MysqlDatabase? db,
    PushDeviceTokenStore? deviceTokens,
    HttpJsonPost? httpPost,
  })  : _db = db,
        deviceTokens = deviceTokens ?? PushDeviceTokenStore(db: db),
        _httpPost = httpPost ?? _defaultHttpPost;

  final DotEnv _env;
  final MysqlDatabase? _db;
  final PushDeviceTokenStore deviceTokens;
  final HttpJsonPost _httpPost;

  Future<Map<String, dynamic>> send({
    required String schoolId,
    required String channel,
    required String recipient,
    required String subject,
    required String body,
    Map<String, dynamic> data = const {},
  }) async {
    final id = 'msg-${DateTime.now().millisecondsSinceEpoch}';
    final normalizedChannel = channel.toUpperCase();
    final smtpConfigured = (_env['SMTP_HOST'] ?? '').isNotEmpty;
    final smsConfigured = (_env['SMS_PROVIDER_URL'] ?? _env['SMS_API_KEY'] ?? '').isNotEmpty;
    final fcmV1Configured =
        (_env['FCM_PROJECT_ID'] ?? '').isNotEmpty && (_env['FCM_ACCESS_TOKEN'] ?? '').isNotEmpty;
    final fcmLegacyConfigured = (_env['FCM_SERVER_KEY'] ?? '').isNotEmpty;

    String provider;
    if (normalizedChannel == 'EMAIL' && smtpConfigured) {
      provider = 'smtp';
    } else if (normalizedChannel == 'SMS' && smsConfigured) {
      provider = 'sms-api';
    } else if ((normalizedChannel == 'PUSH' || normalizedChannel == 'FCM') &&
        (fcmV1Configured || fcmLegacyConfigured)) {
      provider = fcmV1Configured ? 'fcm-v1' : 'fcm-legacy';
    } else {
      provider = 'log';
    }

    var status = 'SENT';
    String? error;

    try {
      if (provider == 'smtp') {
        await _sendSmtp(recipient: recipient, subject: subject, body: body);
      } else if (provider == 'sms-api') {
        await _sendSms(recipient: recipient, body: body);
      } else if (provider == 'fcm-v1') {
        await _sendFcmV1(token: recipient, title: subject, body: body, data: data);
      } else if (provider == 'fcm-legacy') {
        await _sendFcmLegacy(token: recipient, title: subject, body: body, data: data);
      } else {
        stdout.writeln('[MessageDelivery:$channel] $recipient | $subject | ${body.length} chars');
      }
    } catch (e) {
      status = 'FAILED';
      error = e.toString();
    }

    if (_db != null) {
      final conn = await _db.connection();
      await conn.execute(
        '''
        INSERT INTO message_deliveries (id, school_id, channel, recipient, subject, body, status, provider, error_message, created_at, sent_at)
        VALUES (:id, :schoolId, :channel, :recipient, :subject, :body, :status, :provider, :error, NOW(), IF(:status = 'SENT', NOW(), NULL))
        ''',
        {
          'id': id,
          'schoolId': schoolId,
          'channel': channel,
          'recipient': recipient,
          'subject': subject,
          'body': body,
          'status': status,
          'provider': provider,
          'error': error,
        },
      );
    }

    return {'id': id, 'status': status, 'provider': provider, if (error != null) 'error': error};
  }

  /// Retries previously FAILED deliveries in `message_deliveries` and returns count newly delivered.
  Future<int> retryFailed({int limit = 25}) async {
    if (_db == null) return 0;
    final conn = await _db.connection();
    final rows = await conn.execute(
      '''
      SELECT id, channel, recipient, subject, body
      FROM message_deliveries
      WHERE status = 'FAILED'
      ORDER BY created_at ASC
      LIMIT :lim
      ''',
      {'lim': limit},
    );
    var recovered = 0;
    for (final row in rows.rows) {
      final m = row.assoc();
      final id = m['id'] ?? '';
      final channel = (m['channel'] ?? 'EMAIL').toUpperCase();
      final recipient = m['recipient'] ?? '';
      final subject = m['subject'] ?? '';
      final body = m['body'] ?? '';
      try {
        if (channel == 'EMAIL' && (_env['SMTP_HOST'] ?? '').isNotEmpty) {
          await _sendSmtp(recipient: recipient, subject: subject, body: body);
        } else if (channel == 'SMS' &&
            (_env['SMS_PROVIDER_URL'] ?? _env['SMS_API_KEY'] ?? '').isNotEmpty) {
          await _sendSms(recipient: recipient, body: body);
        } else if ((channel == 'PUSH' || channel == 'FCM') &&
            (_env['FCM_PROJECT_ID'] ?? '').isNotEmpty &&
            (_env['FCM_ACCESS_TOKEN'] ?? '').isNotEmpty) {
          await _sendFcmV1(token: recipient, title: subject, body: body, data: const {});
        } else if ((channel == 'PUSH' || channel == 'FCM') &&
            (_env['FCM_SERVER_KEY'] ?? '').isNotEmpty) {
          await _sendFcmLegacy(token: recipient, title: subject, body: body, data: const {});
        } else {
          continue;
        }
        await conn.execute(
          "UPDATE message_deliveries SET status = 'SENT', error_message = NULL, sent_at = NOW() WHERE id = :id",
          {'id': id},
        );
        recovered++;
      } catch (e) {
        await conn.execute(
          'UPDATE message_deliveries SET error_message = :err WHERE id = :id',
          {'id': id, 'err': '$e'},
        );
      }
    }
    return recovered;
  }

  /// Sends push notification to every registered device token for [userId].
  Future<List<Map<String, dynamic>>> sendPushToUser({
    required String schoolId,
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic> data = const {},
  }) async {
    final tokens = await deviceTokens.tokensForUser(schoolId, userId);
    if (tokens.isEmpty) {
      return [
        await send(
          schoolId: schoolId,
          channel: 'PUSH',
          recipient: 'user:$userId',
          subject: title,
          body: body,
          data: data,
        ),
      ];
    }
    final results = <Map<String, dynamic>>[];
    for (final token in tokens) {
      results.add(await send(
        schoolId: schoolId,
        channel: 'PUSH',
        recipient: token,
        subject: title,
        body: body,
        data: data,
      ));
    }
    return results;
  }

  Future<void> _sendFcmV1({
    required String token,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    final projectId = _env['FCM_PROJECT_ID']!.trim();
    final accessToken = _env['FCM_ACCESS_TOKEN']!.trim();
    final uri = Uri.parse('https://fcm.googleapis.com/v1/projects/$projectId/messages:send');
    final res = await _httpPost(
      uri,
      {'Authorization': 'Bearer $accessToken'},
      {
        'message': {
          'token': token,
          'notification': {'title': title, 'body': body},
          if (data.isNotEmpty)
            'data': data.map((k, v) => MapEntry(k, v?.toString() ?? '')),
        },
      },
    );
    if (res.statusCode >= 400) {
      throw StateError('FCM v1 error ${res.statusCode}: ${res.body}');
    }
  }

  Future<void> _sendFcmLegacy({
    required String token,
    required String title,
    required String body,
    required Map<String, dynamic> data,
  }) async {
    final serverKey = _env['FCM_SERVER_KEY']!.trim();
    final uri = Uri.parse('https://fcm.googleapis.com/fcm/send');
    final res = await _httpPost(
      uri,
      {'Authorization': 'key=$serverKey'},
      {
        'to': token,
        'notification': {'title': title, 'body': body},
        if (data.isNotEmpty) 'data': data,
      },
    );
    if (res.statusCode >= 400) {
      throw StateError('FCM legacy error ${res.statusCode}: ${res.body}');
    }
  }

  Future<void> _sendSmtp({
    required String recipient,
    required String subject,
    required String body,
  }) async {
    final host = _env['SMTP_HOST']!;
    final port = int.tryParse(_env['SMTP_PORT'] ?? '587') ?? 587;
    final from = _env['SMTP_FROM'] ?? 'noreply@school.local';
    final user = _env['SMTP_USER'] ?? '';
    final pass = _env['SMTP_PASS'] ?? '';

    final server = user.isNotEmpty
        ? SmtpServer(host, port: port, username: user, password: pass)
        : SmtpServer(host, port: port);

    final message = mailer.Message()
      ..from = mailer.Address(from, 'School ERP')
      ..recipients.add(recipient)
      ..subject = subject
      ..text = body;

    await mailer.send(message, server);
  }

  Future<void> _sendSms({required String recipient, required String body}) async {
    final url = _env['SMS_PROVIDER_URL'];
    if (url == null || url.isEmpty) {
      throw StateError('SMS_PROVIDER_URL is not configured');
    }
    final res = await _httpPost(
      Uri.parse(url),
      const {},
      {
        'to': recipient,
        'message': body,
        if ((_env['SMS_API_KEY'] ?? '').isNotEmpty) 'apiKey': _env['SMS_API_KEY'],
        if ((_env['SMS_SENDER_ID'] ?? '').isNotEmpty) 'sender': _env['SMS_SENDER_ID'],
      },
    );
    if (res.statusCode >= 400) {
      throw StateError('SMS provider error ${res.statusCode}: ${res.body}');
    }
  }

  static Future<({int statusCode, String body})> _defaultHttpPost(
    Uri uri,
    Map<String, String> headers,
    Map<String, dynamic> payload,
  ) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.json;
      headers.forEach(request.headers.set);
      request.write(jsonEncode(payload));
      final response = await request.close();
      final text = await response.transform(utf8.decoder).join();
      return (statusCode: response.statusCode, body: text);
    } finally {
      client.close(force: true);
    }
  }
}
