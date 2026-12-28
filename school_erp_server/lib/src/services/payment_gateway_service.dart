import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';

/// M-Pesa STK push initiation and settlement (Daraja when configured, sandbox otherwise).
class PaymentGatewayService {
  PaymentGatewayService(this._env, this._db, this._finance);

  final DotEnv _env;
  final MysqlDatabase _db;
  final FinanceRepository _finance;

  bool get _sandbox =>
      (_env['MPESA_SANDBOX'] ?? 'true').toLowerCase() == 'true' ||
      (_env['MPESA_CONSUMER_KEY'] ?? '').isEmpty;

  String get _baseUrl => _sandbox
      ? 'https://sandbox.safaricom.co.ke'
      : (_env['MPESA_BASE_URL'] ?? 'https://api.safaricom.co.ke');

  Future<Map<String, dynamic>> initiateMpesa({
    required String schoolId,
    required String invoiceId,
    required String phone,
    required double amount,
    required String actorUserId,
  }) async {
    final normalizedPhone = _normalizePhone(phone);
    final txId = 'mptx-${DateTime.now().millisecondsSinceEpoch}';
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO payment_transactions
        (id, school_id, invoice_id, amount, phone, provider, status, initiated_by_user_id, created_at)
      VALUES
        (:id, :schoolId, :invoiceId, :amount, :phone, 'MPESA', 'PENDING', :actor, NOW())
      ''',
      {
        'id': txId,
        'schoolId': schoolId,
        'invoiceId': invoiceId,
        'amount': amount.toStringAsFixed(2),
        'phone': normalizedPhone,
        'actor': actorUserId,
      },
    );

    String checkoutRequestId;
    String? customerMessage;
    if (_sandbox) {
      checkoutRequestId = 'ws_CO_${DateTime.now().millisecondsSinceEpoch}';
      customerMessage = 'Sandbox STK — confirm via /finance/payments/mpesa/confirm';
    } else {
      final token = await _fetchOAuthToken();
      final stk = await _stkPush(
        token: token,
        phone: normalizedPhone,
        amount: amount,
        accountReference: invoiceId,
        transactionDesc: 'School fees',
      );
      checkoutRequestId = stk['CheckoutRequestID'] as String? ?? '';
      customerMessage = stk['CustomerMessage'] as String?;
      if (checkoutRequestId.isEmpty) {
        await _markFailed(txId, stk['error']?.toString() ?? 'STK push failed');
        return {'error': 'STK push failed', 'details': stk};
      }
    }

    await conn.execute(
      'UPDATE payment_transactions SET checkout_request_id = :checkout WHERE id = :id',
      {'checkout': checkoutRequestId, 'id': txId},
    );

    return {
      'transactionId': txId,
      'checkoutRequestId': checkoutRequestId,
      'status': 'PENDING',
      'customerMessage': customerMessage,
      'sandbox': _sandbox,
    };
  }

  Future<Map<String, dynamic>> confirmMpesa({
    required String schoolId,
    required String transactionId,
    required String mpesaReceipt,
    required String actorUserId,
  }) async {
    final conn = await _db.connection();
    final row = await conn.execute(
      '''
      SELECT * FROM payment_transactions
      WHERE id = :id AND school_id = :schoolId AND status = 'PENDING'
      LIMIT 1
      ''',
      {'id': transactionId, 'schoolId': schoolId},
    );
    if (row.rows.isEmpty) {
      return {'error': 'Transaction not found or already settled'};
    }
    final data = row.rows.first.assoc();
    final invoiceId = data['invoice_id'] ?? '';
    final amount = double.tryParse(data['amount'] ?? '0') ?? 0;

    final payment = await _finance.registerPayment(
      invoiceId: invoiceId,
      amount: amount,
      method: 'MPESA',
      receiverUserId: actorUserId,
      schoolId: schoolId,
      actorUserId: actorUserId,
    );

    await conn.execute(
      '''
      UPDATE payment_transactions
      SET status = 'COMPLETED', mpesa_receipt = :receipt, completed_at = NOW()
      WHERE id = :id
      ''',
      {'receipt': mpesaReceipt, 'id': transactionId},
    );

    return {
      'transactionId': transactionId,
      'status': 'COMPLETED',
      'mpesaReceipt': mpesaReceipt,
      'payment': payment,
    };
  }

  Future<void> _markFailed(String txId, String message) async {
    final conn = await _db.connection();
    await conn.execute(
      'UPDATE payment_transactions SET status = :status, error_message = :msg WHERE id = :id',
      {'status': 'FAILED', 'msg': message, 'id': txId},
    );
  }

  String _normalizePhone(String phone) {
    var p = phone.replaceAll(RegExp(r'\s+'), '');
    if (p.startsWith('+')) p = p.substring(1);
    if (p.startsWith('0')) p = '254${p.substring(1)}';
    if (p.startsWith('7') && p.length == 9) p = '254$p';
    return p;
  }

  Future<String> _fetchOAuthToken() async {
    final key = _env['MPESA_CONSUMER_KEY'] ?? '';
    final secret = _env['MPESA_CONSUMER_SECRET'] ?? '';
    final credentials = base64Encode(utf8.encode('$key:$secret'));
    final client = HttpClient();
    try {
      final req = await client.getUrl(Uri.parse('$_baseUrl/oauth/v1/generate?grant_type=client_credentials'));
      req.headers.set('Authorization', 'Basic $credentials');
      final res = await req.close();
      final body = await utf8.decoder.bind(res).join();
      final json = jsonDecode(body) as Map<String, dynamic>;
      return json['access_token'] as String? ?? '';
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> _stkPush({
    required String token,
    required String phone,
    required double amount,
    required String accountReference,
    required String transactionDesc,
  }) async {
    final shortCode = _env['MPESA_SHORTCODE'] ?? '';
    final passkey = _env['MPESA_PASSKEY'] ?? '';
    final callback = _env['MPESA_CALLBACK_URL'] ?? 'https://example.com/mpesa/callback';
    final timestamp = _timestamp();
    final password = base64Encode(utf8.encode('$shortCode$passkey$timestamp'));

    final payload = {
      'BusinessShortCode': shortCode,
      'Password': password,
      'Timestamp': timestamp,
      'TransactionType': 'CustomerPayBillOnline',
      'Amount': amount.ceil(),
      'PartyA': phone,
      'PartyB': shortCode,
      'PhoneNumber': phone,
      'CallBackURL': callback,
      'AccountReference': accountReference.length > 12 ? accountReference.substring(0, 12) : accountReference,
      'TransactionDesc': transactionDesc.length > 13 ? transactionDesc.substring(0, 13) : transactionDesc,
    };

    final client = HttpClient();
    try {
      final req = await client.postUrl(Uri.parse('$_baseUrl/mpesa/stkpush/v1/processrequest'));
      req.headers.set('Authorization', 'Bearer $token');
      req.headers.contentType = ContentType.json;
      req.write(jsonEncode(payload));
      final res = await req.close();
      final body = await utf8.decoder.bind(res).join();
      return jsonDecode(body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    } finally {
      client.close();
    }
  }

  String _timestamp() {
    final now = DateTime.now().toUtc().add(const Duration(hours: 3));
    return '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }
}
