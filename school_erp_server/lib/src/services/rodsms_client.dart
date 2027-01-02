import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';

typedef RodSmsHttpHandler = Future<RodSmsHttpResponse> Function(RodSmsHttpRequest request);
typedef RodSmsDelayHandler = Future<void> Function(Duration delay);
typedef RodSmsLogHandler = void Function(String line);

class RodSmsHttpRequest {
  const RodSmsHttpRequest({
    required this.method,
    required this.uri,
    required this.headers,
    this.body,
  });

  final String method;
  final Uri uri;
  final Map<String, String> headers;
  final Map<String, dynamic>? body;
}

class RodSmsHttpResponse {
  const RodSmsHttpResponse({
    required this.statusCode,
    required this.body,
    this.headers = const {},
  });

  final int statusCode;
  final String body;
  final Map<String, String> headers;
}

/// Typed exception covering every RodSMS API v1 error code and status.
class RodSmsException implements Exception {
  RodSmsException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.requestId,
    this.fields,
    this.retryAfter,
  });

  final int statusCode;
  final String code;
  final String message;
  final String? requestId;
  final Map<String, dynamic>? fields;
  final Duration? retryAfter;

  /// Only 429 (`rate_limited`) and 5xx (`server_error`) are retryable per API spec.
  bool get isRetryable => statusCode == 429 || (statusCode >= 500 && statusCode < 600);

  String get actionHint => switch (code) {
        'invalid_request' => 'Check recipient phone number format and message text.',
        'unauthorized' => 'Check RODSMS_API_KEY and allowed IP settings.',
        'insufficient_credits' => 'Alert the account owner to top up RodSMS credits.',
        'sender_id_unusable' => 'Use an approved active Sender ID from GET /sender-ids.',
        'insufficient_scope' => 'API key lacks sms:send or sms:read permission.',
        'not_found' => 'Check that the message or campaign ID belongs to this account.',
        'not_cancellable' => 'Campaign already started or is not scheduled.',
        'validation_error' => 'Fix request validation errors${fields != null ? ': $fields' : '.'}',
        'rate_limited' => 'Rate limited; wait and retry with backoff.',
        _ => statusCode >= 500 ? 'Temporary RodSMS server error; safe to retry with same Idempotency-Key.' : message,
      };

  @override
  String toString() {
    final req = (requestId ?? '').isNotEmpty ? ' [request_id=$requestId]' : '';
    return 'RodSmsException($statusCode $code): $message$req';
  }
}

class RodSmsSendResult {
  const RodSmsSendResult({
    required this.id,
    this.campaignId,
    required this.submissionStatus,
    required this.deliveryStatus,
    required this.estimatedSegments,
    required this.reservedCredits,
    required this.excludedRecipients,
    this.requestId,
    this.idempotencyKey,
  });

  final String id;
  final String? campaignId;
  final String submissionStatus;
  final String deliveryStatus;
  final int estimatedSegments;
  final int reservedCredits;
  final List<String> excludedRecipients;
  final String? requestId;
  final String? idempotencyKey;

  Map<String, dynamic> toJson() => {
        'id': id,
        'campaignId': campaignId,
        'submissionStatus': submissionStatus,
        'deliveryStatus': deliveryStatus,
        'estimatedSegments': estimatedSegments,
        'reservedCredits': reservedCredits,
        'excludedRecipients': excludedRecipients,
        if (requestId != null) 'requestId': requestId,
        if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
      };
}

class RodSmsBulkResult {
  const RodSmsBulkResult({
    required this.campaignId,
    required this.messageIds,
    required this.recipientCount,
    required this.submissionStatus,
    required this.deliveryStatus,
    required this.estimatedSegments,
    required this.reservedCredits,
    required this.excludedRecipients,
    this.requestId,
    this.idempotencyKey,
  });

  final String campaignId;
  final List<String> messageIds;
  final int recipientCount;
  final String submissionStatus;
  final String deliveryStatus;
  final int estimatedSegments;
  final int reservedCredits;
  final List<String> excludedRecipients;
  final String? requestId;
  final String? idempotencyKey;

  Map<String, dynamic> toJson() => {
        'campaignId': campaignId,
        'messageIds': messageIds,
        'recipientCount': recipientCount,
        'submissionStatus': submissionStatus,
        'deliveryStatus': deliveryStatus,
        'estimatedSegments': estimatedSegments,
        'reservedCredits': reservedCredits,
        'excludedRecipients': excludedRecipients,
        if (requestId != null) 'requestId': requestId,
        if (idempotencyKey != null) 'idempotencyKey': idempotencyKey,
      };
}

class RodSmsMessageStatus {
  const RodSmsMessageStatus({
    required this.id,
    this.campaignId,
    required this.senderId,
    required this.recipient,
    required this.segments,
    required this.submissionStatus,
    required this.deliveryStatus,
    this.errorMessage,
    this.submittedAt,
    this.createdAt,
    this.requestId,
  });

  final String id;
  final String? campaignId;
  final String senderId;
  final String recipient;
  final int segments;
  final String submissionStatus;
  final String deliveryStatus;
  final String? errorMessage;
  final String? submittedAt;
  final String? createdAt;
  final String? requestId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'campaignId': campaignId,
        'senderId': senderId,
        'recipient': recipient,
        'segments': segments,
        'submissionStatus': submissionStatus,
        'deliveryStatus': deliveryStatus,
        if (errorMessage != null) 'errorMessage': errorMessage,
        if (submittedAt != null) 'submittedAt': submittedAt,
        if (createdAt != null) 'createdAt': createdAt,
        if (requestId != null) 'requestId': requestId,
      };
}

class RodSmsBalance {
  const RodSmsBalance({
    required this.smsCredits,
    required this.currency,
    this.requestId,
  });

  final num smsCredits;
  final String currency;
  final String? requestId;

  Map<String, dynamic> toJson() => {
        'smsCredits': smsCredits,
        'currency': currency,
        if (requestId != null) 'requestId': requestId,
      };
}

class RodSmsSenderId {
  const RodSmsSenderId({
    required this.senderId,
    required this.country,
  });

  final String senderId;
  final String country;

  Map<String, dynamic> toJson() => {'senderId': senderId, 'country': country};
}

class RodSmsCancelResult {
  const RodSmsCancelResult({
    required this.id,
    required this.status,
    required this.creditsReturned,
    this.requestId,
  });

  final String id;
  final String status;
  final num creditsReturned;
  final String? requestId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'creditsReturned': creditsReturned,
        if (requestId != null) 'requestId': requestId,
      };
}

/// Configuration for [RodSmsClient] read from environment variables.
class RodSmsConfig {
  const RodSmsConfig({
    required this.apiKey,
    this.readApiKey,
    this.baseUrl = defaultBaseUrl,
    this.senderId = '',
    this.timeout = const Duration(seconds: 12),
    this.maxRetries = 3,
    this.initialBackoff = const Duration(milliseconds: 500),
  });

  static const String defaultBaseUrl = 'https://www.rodsms.com/api/v1';

  final String apiKey;
  final String? readApiKey;
  final String baseUrl;
  final String senderId;
  final Duration timeout;
  final int maxRetries;
  final Duration initialBackoff;

  bool get isConfigured => apiKey.trim().isNotEmpty;

  String get effectiveReadKey =>
      (readApiKey != null && readApiKey!.trim().isNotEmpty) ? readApiKey!.trim() : apiKey.trim();

  factory RodSmsConfig.fromEnv(DotEnv env) {
    final rawBase = (env['RODSMS_BASE_URL'] ?? '').trim();
    return RodSmsConfig(
      apiKey: (env['RODSMS_API_KEY'] ?? '').trim(),
      readApiKey: (env['RODSMS_READ_API_KEY'] ?? '').trim(),
      baseUrl: rawBase.isEmpty ? defaultBaseUrl : rawBase.replaceAll(RegExp(r'/+$'), ''),
      senderId: (env['RODSMS_SENDER_ID'] ?? '').trim(),
    );
  }
}

/// Reusable RodSMS REST API v1 client (server-side only).
class RodSmsClient {
  RodSmsClient(
    this.config, {
    RodSmsHttpHandler? httpHandler,
    RodSmsDelayHandler? delay,
    RodSmsLogHandler? logError,
  })  : _http = httpHandler ?? _defaultHttpHandler(config.timeout),
        _delay = delay ?? Future<void>.delayed,
        _logError = logError ?? ((line) => stderr.writeln(line));

  factory RodSmsClient.fromEnv(
    DotEnv env, {
    RodSmsHttpHandler? httpHandler,
    RodSmsDelayHandler? delay,
    RodSmsLogHandler? logError,
  }) =>
      RodSmsClient(
        RodSmsConfig.fromEnv(env),
        httpHandler: httpHandler,
        delay: delay,
        logError: logError,
      );

  final RodSmsConfig config;
  final RodSmsHttpHandler _http;
  final RodSmsDelayHandler _delay;
  final RodSmsLogHandler _logError;

  static int _idempSeq = 0;

  static String generateIdempotencyKey([String prefix = 'rodsms']) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${++_idempSeq}';

  /// Normalizes Tanzania phone numbers (`07XXXXXXXX` / `+2557XXXXXXXX` -> `255XXXXXXXXX`).
  static String normalizeRecipient(String raw) {
    var cleaned = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.startsWith('+')) {
      cleaned = cleaned.substring(1);
    }
    if (cleaned.length == 10 && cleaned.startsWith('0')) {
      return '255${cleaned.substring(1)}';
    }
    return cleaned;
  }

  /// POST /messages — queue a single SMS (`transactional`, `promotional`, or `otp`).
  Future<RodSmsSendResult> sendMessage({
    required String recipient,
    required String message,
    String? senderId,
    String smsType = 'transactional',
    String? scheduledAt,
    String? idempotencyKey,
    String? requestId,
  }) async {
    final resolvedSender = (senderId ?? config.senderId).trim();
    if (resolvedSender.isEmpty) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'RODSMS_SENDER_ID is required to send SMS.',
      );
    }
    final normalizedType = smsType.trim().toLowerCase();
    if (!const {'transactional', 'promotional', 'otp'}.contains(normalizedType)) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'sms_type must be transactional, promotional, or otp.',
      );
    }
    final normalizedRecipient = normalizeRecipient(recipient);
    if (normalizedRecipient.isEmpty) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'recipient is required.',
      );
    }
    if (message.isEmpty || message.length > 1000) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'message must be between 1 and 1000 characters.',
      );
    }

    final stableKey = (idempotencyKey != null && idempotencyKey.trim().isNotEmpty)
        ? idempotencyKey.trim()
        : generateIdempotencyKey('msg');

    final body = <String, dynamic>{
      'sender_id': resolvedSender,
      'recipient': normalizedRecipient,
      'message': message,
      'sms_type': normalizedType,
      if (scheduledAt != null && scheduledAt.trim().isNotEmpty) 'scheduled_at': scheduledAt.trim(),
    };

    final res = await _executeWithRetry(
      method: 'POST',
      path: '/messages',
      apiKey: config.apiKey,
      body: body,
      idempotencyKey: stableKey,
      requestId: requestId,
    );
    final data = _asMap(res['data']);
    return RodSmsSendResult(
      id: '${data['id'] ?? ''}',
      campaignId: data['campaign_id']?.toString(),
      submissionStatus: '${data['submission_status'] ?? 'queued'}',
      deliveryStatus: '${data['delivery_status'] ?? 'not_available'}',
      estimatedSegments: (data['estimated_segments'] as num?)?.round() ?? 1,
      reservedCredits: (data['reserved_credits'] as num?)?.round() ?? 1,
      excludedRecipients: ((data['excluded_recipients'] as List?) ?? const []).map((e) => '$e').toList(),
      requestId: res['request_id']?.toString(),
      idempotencyKey: stableKey,
    );
  }

  /// POST /messages/bulk — send the same message to up to 1000 recipients.
  Future<RodSmsBulkResult> sendBulkMessages({
    required List<String> recipients,
    required String message,
    String? senderId,
    String smsType = 'promotional',
    String? scheduledAt,
    String? idempotencyKey,
    String? requestId,
  }) async {
    final resolvedSender = (senderId ?? config.senderId).trim();
    if (resolvedSender.isEmpty) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'RODSMS_SENDER_ID is required to send bulk SMS.',
      );
    }
    final normalizedType = smsType.trim().toLowerCase();
    if (!const {'transactional', 'promotional', 'otp'}.contains(normalizedType)) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'sms_type must be transactional, promotional, or otp.',
      );
    }
    final normalizedList = recipients
        .map(normalizeRecipient)
        .where((r) => r.isNotEmpty)
        .toList();
    if (normalizedList.isEmpty || normalizedList.length > 1000) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'recipients must contain between 1 and 1000 phone numbers per request.',
      );
    }
    if (message.isEmpty || message.length > 1000) {
      throw RodSmsException(
        statusCode: 400,
        code: 'invalid_request',
        message: 'message must be between 1 and 1000 characters.',
      );
    }

    final stableKey = (idempotencyKey != null && idempotencyKey.trim().isNotEmpty)
        ? idempotencyKey.trim()
        : generateIdempotencyKey('bulk');

    final body = <String, dynamic>{
      'sender_id': resolvedSender,
      'recipients': normalizedList,
      'message': message,
      'sms_type': normalizedType,
      if (scheduledAt != null && scheduledAt.trim().isNotEmpty) 'scheduled_at': scheduledAt.trim(),
    };

    final res = await _executeWithRetry(
      method: 'POST',
      path: '/messages/bulk',
      apiKey: config.apiKey,
      body: body,
      idempotencyKey: stableKey,
      requestId: requestId,
    );
    final data = _asMap(res['data']);
    return RodSmsBulkResult(
      campaignId: '${data['campaign_id'] ?? ''}',
      messageIds: ((data['message_ids'] as List?) ?? const []).map((e) => '$e').toList(),
      recipientCount: (data['recipient_count'] as num?)?.round() ?? normalizedList.length,
      submissionStatus: '${data['submission_status'] ?? 'queued'}',
      deliveryStatus: '${data['delivery_status'] ?? 'not_available'}',
      estimatedSegments: (data['estimated_segments'] as num?)?.round() ?? normalizedList.length,
      reservedCredits: (data['reserved_credits'] as num?)?.round() ?? normalizedList.length,
      excludedRecipients: ((data['excluded_recipients'] as List?) ?? const []).map((e) => '$e').toList(),
      requestId: res['request_id']?.toString(),
      idempotencyKey: stableKey,
    );
  }

  /// GET /messages/{id} — inspect submission status (`sms:read`).
  Future<RodSmsMessageStatus> getMessageStatus(String id, {String? requestId}) async {
    final res = await _executeWithRetry(
      method: 'GET',
      path: '/messages/${Uri.encodeComponent(id.trim())}',
      apiKey: config.effectiveReadKey,
      requestId: requestId,
    );
    final data = _asMap(res['data']);
    return RodSmsMessageStatus(
      id: '${data['id'] ?? id}',
      campaignId: data['campaign_id']?.toString(),
      senderId: '${data['sender_id'] ?? ''}',
      recipient: '${data['recipient'] ?? ''}',
      segments: (data['segments'] as num?)?.round() ?? 1,
      submissionStatus: '${data['submission_status'] ?? 'unknown'}',
      deliveryStatus: '${data['delivery_status'] ?? 'not_available'}',
      errorMessage: data['error_message']?.toString(),
      submittedAt: data['submitted_at']?.toString(),
      createdAt: data['created_at']?.toString(),
      requestId: res['request_id']?.toString(),
    );
  }

  /// GET /campaigns/{id} — inspect status and counts for a bulk campaign (`sms:read`).
  Future<Map<String, dynamic>> getCampaignStatus(String id, {String? requestId}) async {
    final res = await _executeWithRetry(
      method: 'GET',
      path: '/campaigns/${Uri.encodeComponent(id.trim())}',
      apiKey: config.effectiveReadKey,
      requestId: requestId,
    );
    return {
      ..._asMap(res['data']),
      if (res['request_id'] != null) 'request_id': res['request_id'],
    };
  }

  /// GET /balance — retrieve remaining SMS credits (`sms:read`).
  Future<RodSmsBalance> getBalance({String? requestId}) async {
    final res = await _executeWithRetry(
      method: 'GET',
      path: '/balance',
      apiKey: config.effectiveReadKey,
      requestId: requestId,
    );
    final data = _asMap(res['data']);
    return RodSmsBalance(
      smsCredits: (data['sms_credits'] as num?) ?? 0,
      currency: '${data['currency'] ?? 'credits'}',
      requestId: res['request_id']?.toString(),
    );
  }

  /// GET /sender-ids — retrieve approved active Sender IDs (`sms:read`).
  Future<List<RodSmsSenderId>> listSenderIds({String? requestId}) async {
    final res = await _executeWithRetry(
      method: 'GET',
      path: '/sender-ids',
      apiKey: config.effectiveReadKey,
      requestId: requestId,
    );
    final rawList = (res['data'] as List?) ?? const [];
    return rawList
        .whereType<Map>()
        .map(
          (item) => RodSmsSenderId(
            senderId: '${item['sender_id'] ?? ''}',
            country: '${item['country'] ?? 'TZ'}',
          ),
        )
        .toList();
  }

  /// POST /campaigns/{id}/cancel — cancel a scheduled campaign before start (`sms:send`).
  Future<RodSmsCancelResult> cancelCampaign(
    String id, {
    String? idempotencyKey,
    String? requestId,
  }) async {
    final stableKey = (idempotencyKey != null && idempotencyKey.trim().isNotEmpty)
        ? idempotencyKey.trim()
        : generateIdempotencyKey('cancel-${id.trim()}');

    final res = await _executeWithRetry(
      method: 'POST',
      path: '/campaigns/${Uri.encodeComponent(id.trim())}/cancel',
      apiKey: config.apiKey,
      body: const <String, dynamic>{},
      idempotencyKey: stableKey,
      requestId: requestId,
    );
    final data = _asMap(res['data']);
    return RodSmsCancelResult(
      id: '${data['id'] ?? id}',
      status: '${data['status'] ?? 'cancelled'}',
      creditsReturned: (data['credits_returned'] as num?) ?? 0,
      requestId: res['request_id']?.toString(),
    );
  }

  Future<Map<String, dynamic>> _executeWithRetry({
    required String method,
    required String path,
    required String apiKey,
    Map<String, dynamic>? body,
    String? idempotencyKey,
    String? requestId,
  }) async {
    final key = apiKey.trim();
    if (key.isEmpty) {
      throw RodSmsException(
        statusCode: 401,
        code: 'unauthorized',
        message: 'RODSMS_API_KEY is not configured.',
        requestId: requestId,
      );
    }

    final uri = Uri.parse('${config.baseUrl}$path');
    final headers = <String, String>{
      'Authorization': 'Bearer $key',
      'Accept': 'application/json',
      if (method == 'POST') 'Content-Type': 'application/json',
      if (method == 'POST' && idempotencyKey != null) 'Idempotency-Key': idempotencyKey,
      if (requestId != null && requestId.trim().isNotEmpty) 'X-Request-ID': requestId.trim(),
    };

    final req = RodSmsHttpRequest(
      method: method,
      uri: uri,
      headers: headers,
      body: body,
    );

    final attempts = 1 + config.maxRetries.clamp(0, 5);
    for (var attempt = 0; attempt < attempts; attempt++) {
      RodSmsHttpResponse response;
      try {
        response = await _http(req).timeout(config.timeout);
      } on TimeoutException {
        final err = RodSmsException(
          statusCode: 504,
          code: 'server_error',
          message: 'RodSMS request timed out after ${config.timeout.inSeconds}s.',
          requestId: requestId,
        );
        _logFailure(method, path, err);
        if (attempt < attempts - 1) {
          await _delay(_backoffFor(attempt, null));
          continue;
        }
        throw err;
      } on SocketException catch (e) {
        final err = RodSmsException(
          statusCode: 503,
          code: 'server_error',
          message: 'RodSMS network error: ${e.message}',
          requestId: requestId,
        );
        _logFailure(method, path, err);
        if (attempt < attempts - 1) {
          await _delay(_backoffFor(attempt, null));
          continue;
        }
        throw err;
      }

      final decoded = _tryDecodeMap(response.body);
      final respRequestId = decoded['request_id']?.toString() ??
          _headerIgnoreCase(response.headers, 'x-request-id') ??
          requestId;

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (decoded['success'] == false) {
          final err = _parseError(response.statusCode, response.headers, decoded, respRequestId);
          _logFailure(method, path, err);
          throw err;
        }
        return decoded;
      }

      final err = _parseError(response.statusCode, response.headers, decoded, respRequestId);
      _logFailure(method, path, err);
      if (err.isRetryable && attempt < attempts - 1) {
        await _delay(_backoffFor(attempt, err.retryAfter));
        continue;
      }
      throw err;
    }

    throw RodSmsException(
      statusCode: 500,
      code: 'server_error',
      message: 'RodSMS request failed after retries.',
      requestId: requestId,
    );
  }

  Duration _backoffFor(int attempt, Duration? retryAfter) {
    if (retryAfter != null && retryAfter > Duration.zero) {
      return retryAfter;
    }
    return config.initialBackoff * (1 << attempt);
  }

  void _logFailure(String method, String path, RodSmsException err) {
    _logError(
      '[RodSMS] $method $path failed: status=${err.statusCode} code=${err.code} '
      'request_id=${err.requestId ?? 'none'} message=${err.message}',
    );
  }

  static RodSmsException _parseError(
    int statusCode,
    Map<String, String> headers,
    Map<String, dynamic> decoded,
    String? requestId,
  ) {
    final errObj = decoded['error'] is Map ? Map<String, dynamic>.from(decoded['error'] as Map) : const <String, dynamic>{};
    final defaultCode = switch (statusCode) {
      400 => 'invalid_request',
      401 => 'unauthorized',
      402 => 'insufficient_credits',
      403 => 'insufficient_scope',
      404 => 'not_found',
      409 => 'not_cancellable',
      422 => 'validation_error',
      429 => 'rate_limited',
      _ => statusCode >= 500 ? 'server_error' : 'api_error',
    };
    final code = '${errObj['code'] ?? defaultCode}';
    final message = '${errObj['message'] ?? decoded['message'] ?? 'HTTP $statusCode'}';
    final fields = errObj['fields'] is Map ? Map<String, dynamic>.from(errObj['fields'] as Map) : null;
    final retryAfterRaw = _headerIgnoreCase(headers, 'retry-after');
    Duration? retryAfter;
    if (retryAfterRaw != null) {
      final secs = int.tryParse(retryAfterRaw.trim());
      if (secs != null && secs > 0) retryAfter = Duration(seconds: secs);
    }
    return RodSmsException(
      statusCode: statusCode,
      code: code,
      message: message,
      requestId: requestId,
      fields: fields,
      retryAfter: retryAfter,
    );
  }

  static String? _headerIgnoreCase(Map<String, String> headers, String key) {
    final target = key.toLowerCase();
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == target) return entry.value;
    }
    return null;
  }

  static Map<String, dynamic> _tryDecodeMap(String body) {
    if (body.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return const {};
  }

  static Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }

  static RodSmsHttpHandler _defaultHttpHandler(Duration timeout) {
    return (RodSmsHttpRequest req) async {
      final client = HttpClient()..connectionTimeout = timeout;
      try {
        final httpReq = await client.openUrl(req.method, req.uri).timeout(timeout);
        req.headers.forEach(httpReq.headers.set);
        if (req.body != null) {
          httpReq.write(jsonEncode(req.body));
        }
        final httpRes = await httpReq.close().timeout(timeout);
        final respBody = await httpRes.transform(utf8.decoder).join().timeout(timeout);
        final respHeaders = <String, String>{};
        httpRes.headers.forEach((name, values) {
          if (values.isNotEmpty) respHeaders[name.toLowerCase()] = values.join(',');
        });
        return RodSmsHttpResponse(
          statusCode: httpRes.statusCode,
          body: respBody,
          headers: respHeaders,
        );
      } finally {
        client.close(force: true);
      }
    };
  }
}
