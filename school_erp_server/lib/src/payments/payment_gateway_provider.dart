/// Provider-agnostic payment gateway contract.
abstract class PaymentGatewayProvider {
  String get providerCode;

  Future<Map<String, dynamic>> initiate({
    required String schoolId,
    required String invoiceId,
    required String phone,
    required double amount,
    required String actorUserId,
  });

  Future<Map<String, dynamic>> confirm({
    required String transactionId,
    required String actorUserId,
    String? schoolId,
    String? receiptReference,
  });
}

/// Registry — add M-Pesa, Airtel, Mixx, bank adapters without hardcoding callers.
class PaymentGatewayRegistry {
  PaymentGatewayRegistry(this._providers);

  final Map<String, PaymentGatewayProvider> _providers;

  PaymentGatewayProvider? resolve(String code) => _providers[code.toUpperCase()];

  List<String> get availableProviders => _providers.keys.toList();

  Future<Map<String, dynamic>> initiate({
    required String providerCode,
    required String schoolId,
    required String invoiceId,
    required String phone,
    required double amount,
    required String actorUserId,
  }) async {
    final provider = resolve(providerCode);
    if (provider == null) {
      return {'error': 'Unsupported payment provider: $providerCode'};
    }
    return provider.initiate(
      schoolId: schoolId,
      invoiceId: invoiceId,
      phone: phone,
      amount: amount,
      actorUserId: actorUserId,
    );
  }
}
