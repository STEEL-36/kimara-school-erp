import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/rodsms_client.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import 'helpers/api_test_harness.dart';

void main() {
  group('RodSmsClient (Mocked HTTP)', () {
    test('reads configuration from RODSMS_* environment variables and normalizes base URL', () {
      final env = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'RODSMS_API_KEY': 'rodsms_live_send_secret',
          'RODSMS_READ_API_KEY': 'rodsms_live_read_secret',
          'RODSMS_BASE_URL': 'https://www.rodsms.com/api/v1/',
          'RODSMS_SENDER_ID': 'KIMARA',
        });

      final cfg = RodSmsConfig.fromEnv(env);
      expect(cfg.apiKey, 'rodsms_live_send_secret');
      expect(cfg.effectiveReadKey, 'rodsms_live_read_secret');
      expect(cfg.baseUrl, 'https://www.rodsms.com/api/v1');
      expect(cfg.senderId, 'KIMARA');
      expect(cfg.isConfigured, isTrue);

      final fallbackEnv = DotEnv(includePlatformEnvironment: false)
        ..addAll({'RODSMS_API_KEY': 'rodsms_live_only'});
      final fallbackCfg = RodSmsConfig.fromEnv(fallbackEnv);
      expect(fallbackCfg.baseUrl, RodSmsConfig.defaultBaseUrl);
      expect(fallbackCfg.effectiveReadKey, 'rodsms_live_only');
    });

    test('sendMessage posts POST /messages with Bearer auth, Idempotency-Key, TZ number normalization, and parses 202', () async {
      final requests = <RodSmsHttpRequest>[];
      final client = RodSmsClient(
        const RodSmsConfig(
          apiKey: 'rodsms_live_send_123',
          senderId: 'KIMARAERP',
        ),
        httpHandler: (req) async {
          requests.add(req);
          return RodSmsHttpResponse(
            statusCode: 202,
            body: jsonEncode({
              'success': true,
              'data': {
                'id': 'msg_42',
                'campaign_id': null,
                'submission_status': 'queued',
                'delivery_status': 'not_available',
                'estimated_segments': 1,
                'reserved_credits': 1,
                'excluded_recipients': [],
              },
              'request_id': 'req_abc_1',
            }),
          );
        },
      );

      final res = await client.sendMessage(
        recipient: '0712345678',
        message: 'Habari {first_name}, fee balance update.',
        smsType: 'transactional',
        scheduledAt: '2027-10-05T09:00:00+03:00',
        idempotencyKey: 'fee-inv-99',
        requestId: 'trace-99',
      );

      expect(requests.length, 1);
      final req = requests.single;
      expect(req.method, 'POST');
      expect(req.uri.toString(), 'https://www.rodsms.com/api/v1/messages');
      expect(req.headers['Authorization'], 'Bearer rodsms_live_send_123');
      expect(req.headers['Content-Type'], 'application/json');
      expect(req.headers['Idempotency-Key'], 'fee-inv-99');
      expect(req.headers['X-Request-ID'], 'trace-99');
      expect(req.body!['sender_id'], 'KIMARAERP');
      expect(req.body!['recipient'], '255712345678');
      expect(req.body!['sms_type'], 'transactional');
      expect(req.body!['scheduled_at'], '2027-10-05T09:00:00+03:00');

      expect(res.id, 'msg_42');
      expect(res.submissionStatus, 'queued');
      expect(res.deliveryStatus, 'not_available');
      expect(res.reservedCredits, 1);
      expect(res.requestId, 'req_abc_1');
    });

    test('sendBulkMessages posts POST /messages/bulk and rejects >1000 recipients locally', () async {
      final requests = <RodSmsHttpRequest>[];
      final client = RodSmsClient(
        const RodSmsConfig(apiKey: 'rodsms_live_send_123', senderId: 'KIMARA'),
        httpHandler: (req) async {
          requests.add(req);
          return RodSmsHttpResponse(
            statusCode: 202,
            body: jsonEncode({
              'success': true,
              'data': {
                'campaign_id': 'cmp_7',
                'message_ids': ['msg_1', 'msg_2'],
                'recipient_count': 2,
                'submission_status': 'queued',
                'delivery_status': 'not_available',
                'estimated_segments': 2,
                'reserved_credits': 2,
                'excluded_recipients': ['255700000000'],
              },
              'request_id': 'req_bulk_1',
            }),
          );
        },
      );

      final bulkRes = await client.sendBulkMessages(
        recipients: ['0712345678', '+255712345679'],
        message: 'School closes Friday.',
        smsType: 'promotional',
        idempotencyKey: 'term-close-2027',
      );

      expect(requests.single.uri.path, '/api/v1/messages/bulk');
      expect(requests.single.body!['recipients'], ['255712345678', '255712345679']);
      expect(bulkRes.campaignId, 'cmp_7');
      expect(bulkRes.messageIds, ['msg_1', 'msg_2']);
      expect(bulkRes.excludedRecipients, ['255700000000']);

      final tooMany = List.generate(1001, (i) => '25571234${i.toString().padLeft(4, '0')}');
      expect(
        () => client.sendBulkMessages(recipients: tooMany, message: 'Test'),
        throwsA(isA<RodSmsException>().having((e) => e.code, 'code', 'invalid_request')),
      );
      expect(requests.length, 1); // local check didn't hit network
    });

    test('read endpoints use readApiKey and cancelCampaign calls POST /campaigns/{id}/cancel', () async {
      final calls = <RodSmsHttpRequest>[];
      final client = RodSmsClient(
        const RodSmsConfig(
          apiKey: 'rodsms_live_send_key',
          readApiKey: 'rodsms_live_read_key',
          senderId: 'KIMARA',
        ),
        httpHandler: (req) async {
          calls.add(req);
          if (req.uri.path == '/api/v1/balance') {
            return RodSmsHttpResponse(
              statusCode: 200,
              body: jsonEncode({
                'success': true,
                'data': {'sms_credits': 1250, 'currency': 'credits'},
                'request_id': 'req_bal',
              }),
            );
          }
          if (req.uri.path == '/api/v1/sender-ids') {
            return RodSmsHttpResponse(
              statusCode: 200,
              body: jsonEncode({
                'success': true,
                'data': [
                  {'sender_id': 'KIMARA', 'country': 'TZ'},
                ],
                'request_id': 'req_sid',
              }),
            );
          }
          if (req.uri.path == '/api/v1/messages/msg_42') {
            return RodSmsHttpResponse(
              statusCode: 200,
              body: jsonEncode({
                'success': true,
                'data': {
                  'id': 'msg_42',
                  'campaign_id': null,
                  'sender_id': 'KIMARA',
                  'recipient': '255712345678',
                  'segments': 1,
                  'submission_status': 'submitted',
                  'delivery_status': 'not_available',
                  'error_message': null,
                  'submitted_at': '2027-01-02T12:00:00Z',
                  'created_at': '2027-01-02T11:59:58Z',
                },
                'request_id': 'req_msg_status',
              }),
            );
          }
          if (req.uri.path == '/api/v1/campaigns/cmp_7') {
            return RodSmsHttpResponse(
              statusCode: 200,
              body: jsonEncode({
                'success': true,
                'data': {'id': 'cmp_7', 'status': 'completed', 'recipient_count': 2},
                'request_id': 'req_cmp',
              }),
            );
          }
          return RodSmsHttpResponse(
            statusCode: 200,
            body: jsonEncode({
              'success': true,
              'data': {'id': 'cmp_7', 'status': 'cancelled', 'credits_returned': 2},
              'request_id': 'req_cancel',
            }),
          );
        },
      );

      final bal = await client.getBalance();
      expect(bal.smsCredits, 1250);
      expect(calls.last.headers['Authorization'], 'Bearer rodsms_live_read_key');

      final senders = await client.listSenderIds();
      expect(senders.single.senderId, 'KIMARA');
      expect(senders.single.country, 'TZ');

      final msg = await client.getMessageStatus('msg_42');
      expect(msg.submissionStatus, 'submitted');
      expect(msg.deliveryStatus, 'not_available');

      final cmp = await client.getCampaignStatus('cmp_7');
      expect(cmp['status'], 'completed');

      final canceled = await client.cancelCampaign('cmp_7', idempotencyKey: 'cancel-cmp-7');
      expect(canceled.status, 'cancelled');
      expect(canceled.creditsReturned, 2);
      expect(calls.last.headers['Authorization'], 'Bearer rodsms_live_send_key');
      expect(calls.last.headers['Idempotency-Key'], 'cancel-cmp-7');
    });

    test('retries ONLY 429 (honoring Retry-After) and 5xx with backoff, keeping exact Idempotency-Key', () async {
      final attempts = <RodSmsHttpRequest>[];
      final delays = <Duration>[];
      final logs = <String>[];

      // 429 (Retry-After: 2) -> 503 -> 202
      var count = 0;
      final client = RodSmsClient(
        const RodSmsConfig(
          apiKey: 'rodsms_live_secret_do_not_log',
          senderId: 'KIMARA',
          maxRetries: 3,
          initialBackoff: Duration(milliseconds: 100),
        ),
        delay: (d) async => delays.add(d),
        logError: logs.add,
        httpHandler: (req) async {
          attempts.add(req);
          count++;
          if (count == 1) {
            return RodSmsHttpResponse(
              statusCode: 429,
              headers: {'retry-after': '2'},
              body: jsonEncode({
                'success': false,
                'error': {'code': 'rate_limited', 'message': 'Slow down'},
                'request_id': 'req_429',
              }),
            );
          }
          if (count == 2) {
            return RodSmsHttpResponse(
              statusCode: 503,
              body: jsonEncode({
                'success': false,
                'error': {'code': 'server_error', 'message': 'Upstream down'},
                'request_id': 'req_503',
              }),
            );
          }
          return RodSmsHttpResponse(
            statusCode: 202,
            body: jsonEncode({
              'success': true,
              'data': {
                'id': 'msg_ok',
                'submission_status': 'queued',
                'delivery_status': 'not_available',
                'estimated_segments': 1,
                'reserved_credits': 1,
                'excluded_recipients': [],
              },
              'request_id': 'req_202',
            }),
          );
        },
      );

      final res = await client.sendMessage(recipient: '255712345678', message: 'OTP: 123456', smsType: 'otp');
      expect(res.id, 'msg_ok');
      expect(attempts.length, 3);
      // Same generated Idempotency-Key reused across all retries
      final keys = attempts.map((a) => a.headers['Idempotency-Key']).toSet();
      expect(keys.length, 1);
      expect(keys.single, isNotEmpty);
      expect(delays, [const Duration(seconds: 2), const Duration(milliseconds: 200)]);
      expect(logs.any((l) => l.contains('request_id=req_429')), isTrue);
      expect(logs.any((l) => l.contains('request_id=req_503')), isTrue);
      expect(logs.any((l) => l.contains('rodsms_live_secret_do_not_log')), isFalse);
    });

    test('maps every documented non-retryable error code cleanly with zero retries', () async {
      final errorCases = <(int, String, Map<String, dynamic>?)>[
        (400, 'invalid_request', null),
        (401, 'unauthorized', null),
        (402, 'insufficient_credits', null),
        (403, 'sender_id_unusable', null),
        (403, 'insufficient_scope', null),
        (404, 'not_found', null),
        (409, 'not_cancellable', null),
        (422, 'validation_error', {'scheduled_at': 'Must be at least 2 minutes ahead'}),
      ];

      for (final (status, code, fields) in errorCases) {
        var hits = 0;
        final logs = <String>[];
        final client = RodSmsClient(
          const RodSmsConfig(apiKey: 'rodsms_live_key', senderId: 'KIMARA', maxRetries: 3),
          delay: (_) async {},
          logError: logs.add,
          httpHandler: (_) async {
            hits++;
            return RodSmsHttpResponse(
              statusCode: status,
              body: jsonEncode({
                'success': false,
                'error': {
                  'code': code,
                  'message': 'Error $code',
                  if (fields != null) 'fields': fields,
                },
                'request_id': 'req_$code',
              }),
            );
          },
        );

        await expectLater(
          () => client.sendMessage(recipient: '255712345678', message: 'Hello'),
          throwsA(
            isA<RodSmsException>()
                .having((e) => e.statusCode, 'statusCode', status)
                .having((e) => e.code, 'code', code)
                .having((e) => e.requestId, 'requestId', 'req_$code')
                .having((e) => e.isRetryable, 'isRetryable', isFalse)
                .having((e) => e.fields, 'fields', fields),
          ),
        );
        expect(hits, 1, reason: '$status $code must not retry');
        expect(logs.single, contains('request_id=req_$code'));
      }
    });

    test('MessageDeliveryService delegates SMS to RodSmsClient returning QUEUED without claiming delivered', () async {
      final captured = <RodSmsHttpRequest>[];
      final env = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'RODSMS_API_KEY': 'rodsms_live_erp_key',
          'RODSMS_SENDER_ID': 'KIMARA',
        });

      final rodClient = RodSmsClient.fromEnv(
        env,
        httpHandler: (req) async {
          captured.add(req);
          if (req.uri.path == '/api/v1/messages/bulk') {
            return RodSmsHttpResponse(
              statusCode: 202,
              body: jsonEncode({
                'success': true,
                'data': {
                  'campaign_id': 'cmp_erp_1',
                  'message_ids': ['msg_a', 'msg_b'],
                  'recipient_count': 2,
                  'submission_status': 'queued',
                  'delivery_status': 'not_available',
                  'estimated_segments': 2,
                  'reserved_credits': 2,
                  'excluded_recipients': [],
                },
                'request_id': 'req_erp_bulk',
              }),
            );
          }
          return RodSmsHttpResponse(
            statusCode: 202,
            body: jsonEncode({
              'success': true,
              'data': {
                'id': 'msg_erp_1',
                'submission_status': 'queued',
                'delivery_status': 'not_available',
                'estimated_segments': 1,
                'reserved_credits': 1,
                'excluded_recipients': [],
              },
              'request_id': 'req_erp_single',
            }),
          );
        },
      );

      final delivery = MessageDeliveryService(env, rodSmsClient: rodClient);
      final single = await delivery.send(
        schoolId: 'sch-1',
        channel: 'SMS',
        recipient: '0712000111',
        subject: 'Fee Reminder',
        body: 'Please settle Term I fee balance.',
      );
      expect(single['provider'], 'rodsms');
      expect(single['status'], 'QUEUED');
      expect(single['submissionStatus'], 'queued');
      expect(single['deliveryStatus'], 'not_available');
      expect(single['providerMessageId'], 'msg_erp_1');
      expect(captured.single.body!['recipient'], '255712000111');

      final bulk = await delivery.sendBulkSms(
        schoolId: 'sch-1',
        recipients: List.generate(1002, (i) => '071200${i.toString().padLeft(4, '0')}'),
        message: 'Term II opens Monday.',
      );
      expect(bulk['provider'], 'rodsms');
      expect(bulk['status'], 'QUEUED');
      expect((bulk['campaigns'] as List).length, 2); // chunked at 1000 + 2
    });

    test('HTTP /api/v1/sms/* enforces RBAC and never exposes RODSMS_API_KEY', () async {
      final api = await ApiTestHarness.start();
      final cashierToken = await api.login('cashier-a@dello.test');
      final adminToken = await api.login(TestFixtures.adminAEmail);

      final deniedBal = await api.get('/api/v1/sms/balance', token: cashierToken);
      expect(deniedBal.status, HttpStatus.forbidden);

      final deniedSend = await api.post(
        '/api/v1/sms/send',
        token: cashierToken,
        body: {'recipient': '255712345678', 'message': 'Test'},
      );
      expect(deniedSend.status, HttpStatus.forbidden);

      // In test harness RODSMS_API_KEY is unset -> clean 503 with configured: false
      final adminBal = await api.get('/api/v1/sms/balance', token: adminToken);
      expect(adminBal.status, HttpStatus.serviceUnavailable);
      expect(adminBal.json?['configured'], isFalse);

      // Admin send falls back to log delivery when RODSMS_API_KEY is unset
      final adminSend = await api.post(
        '/api/v1/sms/send',
        token: adminToken,
        body: {'recipient': '0712345678', 'message': 'Hello Parent'},
      );
      expect(adminSend.status, HttpStatus.ok);
      expect(adminSend.json?['provider'], 'log');
    });
  });
}
