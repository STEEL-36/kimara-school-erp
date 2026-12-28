import 'package:school_erp_server/src/repositories/fee_adjustments_repository.dart';

/// Dev/test in-memory adjustments (see [buildFeeAdjustmentsRepository] for MySQL).
class FeeAdjustmentsStore {
  FeeAdjustmentsStore._();

  static final InMemoryFeeAdjustmentsRepository shared = InMemoryFeeAdjustmentsRepository.shared;

  static void reset() => shared.reset();
}
