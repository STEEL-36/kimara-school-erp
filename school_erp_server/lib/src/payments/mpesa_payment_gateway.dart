import 'package:school_erp_server/src/payments/payment_gateway_provider.dart';
import 'package:school_erp_server/src/services/payment_gateway_service.dart';

/// M-Pesa adapter wrapping existing Daraja/sandbox implementation.
class MpesaPaymentGateway implements PaymentGatewayProvider {
  MpesaPaymentGateway(this._service);

  final PaymentGatewayService _service;

  @override
  String get providerCode => 'MPESA';

  @override
  Future<Map<String, dynamic>> initiate({
    required String schoolId,
    required String invoiceId,
    required String phone,
    required double amount,
    required String actorUserId,
  }) =>
      _service.initiateMpesa(
        schoolId: schoolId,
        invoiceId: invoiceId,
        phone: phone,
        amount: amount,
        actorUserId: actorUserId,
      );

  @override
  Future<Map<String, dynamic>> confirm({
    required String transactionId,
    required String actorUserId,
    String? schoolId,
    String? receiptReference,
  }) =>
      _service.confirmMpesa(
        schoolId: schoolId ?? '',
        transactionId: transactionId,
        mpesaReceipt: receiptReference ?? 'CONFIRM-${DateTime.now().millisecondsSinceEpoch}',
        actorUserId: actorUserId,
      );
}

/// Placeholder adapters for future regional providers.
class AirtelMoneyPaymentGateway implements PaymentGatewayProvider {
  @override
  String get providerCode => 'AIRTEL';

  @override
  Future<Map<String, dynamic>> initiate({
    required String schoolId,
    required String invoiceId,
    required String phone,
    required double amount,
    required String actorUserId,
  }) async =>
      {'error': 'Airtel Money integration pending configuration', 'provider': providerCode};

  @override
  Future<Map<String, dynamic>> confirm({
    required String transactionId,
    required String actorUserId,
    String? schoolId,
    String? receiptReference,
  }) async =>
      {'error': 'Airtel Money confirm not configured'};
}

class MixxPaymentGateway implements PaymentGatewayProvider {
  @override
  String get providerCode => 'MIXX';

  @override
  Future<Map<String, dynamic>> initiate({
    required String schoolId,
    required String invoiceId,
    required String phone,
    required double amount,
    required String actorUserId,
  }) async =>
      {'error': 'Mixx by Yas integration pending configuration', 'provider': providerCode};

  @override
  Future<Map<String, dynamic>> confirm({
    required String transactionId,
    required String actorUserId,
    String? schoolId,
    String? receiptReference,
  }) async =>
      {'error': 'Mixx confirm not configured'};
}

class BankApiPaymentGateway implements PaymentGatewayProvider {
  @override
  String get providerCode => 'BANK';

  @override
  Future<Map<String, dynamic>> initiate({
    required String schoolId,
    required String invoiceId,
    required String phone,
    required double amount,
    required String actorUserId,
  }) async =>
      {'error': 'Bank API integration pending configuration', 'provider': providerCode};

  @override
  Future<Map<String, dynamic>> confirm({
    required String transactionId,
    required String actorUserId,
    String? schoolId,
    String? receiptReference,
  }) async =>
      {'error': 'Bank confirm not configured'};
}
