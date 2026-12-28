import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/finance/domain/invoice.dart';

final invoicesProvider = FutureProvider<List<Invoice>>((ref) async {
  return ref.watch(financeRepositoryProvider).listInvoices();
});

final feeStructuresProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(financeRepositoryProvider).listFeeStructures();
});

final isParentFinanceViewProvider = Provider<bool>((ref) {
  return ref.watch(authSessionProvider)?.roles.contains(UserRole.parent) == true;
});

final feeAdjustmentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(financeRepositoryProvider).listAdjustments();
});

final journalEntriesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(financeRepositoryProvider).listJournalEntries();
});

final billingRunsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(financeRepositoryProvider).listBillingRuns();
});

final chartOfAccountsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(financeRepositoryProvider).listAccounts();
});
