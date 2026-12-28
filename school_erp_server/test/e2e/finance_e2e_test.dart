@Tags(['e2e'])
import 'dart:io';

import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import '../helpers/api_test_harness.dart';

void main() {
  late ApiTestHarness api;

  setUpAll(() async {
    api = await ApiTestHarness.start();
  });

  group('Finance E2E (in-memory)', () {
    test('accounts staff can list invoices', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/finance/invoices', token: token);
      expect(res.status, HttpStatus.ok);
      expect(res.json?['items'], isList);
    });

    test('driver cannot access finance', () async {
      final token = await api.login(TestFixtures.driverAEmail);
      final res = await api.get('/api/v1/finance/invoices', token: token);
      expect(res.status, HttpStatus.forbidden);
    });

    test('fee structures available in dev billing mode', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/finance/fee-structures', token: token);
      expect(res.status, HttpStatus.ok);
      expect(res.json?['items'], isList);
    });

    test('payment posts journal entry to general ledger', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final pay = await api.post(
        '/api/v1/finance/payments',
        token: token,
        body: {
          'invoiceId': 'inv-a-001',
          'amount': 50000,
          'method': 'CASH',
        },
      );
      expect(pay.status, HttpStatus.ok);
      expect(pay.json?['journalEntry'], isNotNull);

      final journal = await api.get('/api/v1/finance/journal-entries', token: token);
      expect(journal.status, HttpStatus.ok);
      final items = journal.json?['items'] as List<dynamic>? ?? [];
      final paymentEntry = items.cast<Map>().firstWhere(
            (e) => e['referenceType'] == 'PAYMENT',
            orElse: () => {},
          );
      expect(paymentEntry.isNotEmpty, isTrue);
      final lines = paymentEntry['lines'] as List<dynamic>? ?? [];
      expect(lines.length, greaterThanOrEqualTo(2));
    });

    test('chart of accounts is seeded', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/finance/accounts', token: token);
      expect(res.status, HttpStatus.ok);
      final items = res.json?['items'] as List<dynamic>? ?? [];
      expect(items.length, greaterThanOrEqualTo(10));
      expect(items.any((a) => (a as Map)['code'] == '4100'), isTrue);
    });

    test('scholarship adjustment can be saved', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.post(
        '/api/v1/finance/adjustments',
        token: token,
        body: {
          'studentId': TestFixtures.studentAId,
          'type': 'SCHOLARSHIP',
          'amountTzs': 100000,
          'reason': 'Merit award',
        },
      );
      expect(res.status, HttpStatus.created);
      expect(res.json?['studentId'], TestFixtures.studentAId);
    });
  });
}
