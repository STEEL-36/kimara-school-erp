import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/printing_officer/data/printing_officer_repository.dart';

final printingOfficerJobsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(printingOfficerRepositoryProvider).listJobs());
final printingOfficerPrintersProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(printingOfficerRepositoryProvider).listPrinters());
final printingOfficerInventoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(printingOfficerRepositoryProvider).listInventory());
final printingOfficerScansProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(printingOfficerRepositoryProvider).listScans());
final printingOfficerLogsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(printingOfficerRepositoryProvider).listLogs());
final printingOfficerReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(printingOfficerRepositoryProvider).loadReports());
