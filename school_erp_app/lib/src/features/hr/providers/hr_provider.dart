import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';

final hrDashboardProvider = FutureProvider<Map<String, dynamic>>(
  (ref) => ref.watch(hrRepositoryProvider).loadDashboard(),
);

final hrEmployeesProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hrRepositoryProvider).listEmployees(),
);

final hrEmployeeProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, employeeId) => ref.watch(hrRepositoryProvider).getEmployee(employeeId),
);

final hrPayrollRunsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hrRepositoryProvider).listPayrollRuns(),
);

final hrPayslipsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, payrollRunId) => ref.watch(hrRepositoryProvider).listPayslips(payrollRunId),
);

final hrLeaveProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hrRepositoryProvider).listLeave(),
);

final hrAttendanceProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hrRepositoryProvider).listAttendance(),
);

final hrSelfServiceProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hrRepositoryProvider).loadSelfService(),
);

final hrReportProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>(
  (ref, type) => ref.watch(hrRepositoryProvider).loadReports(type: type),
);

final hrReviewsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hrRepositoryProvider).listReviews(),
);

final hrDisciplinaryProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hrRepositoryProvider).listDisciplinary(),
);

final hrTrainingProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hrRepositoryProvider).listTraining(),
);

final hrDocumentBytesProvider = FutureProvider.family<Uint8List?, String>(
  (ref, documentId) async {
    if (documentId.isEmpty) return null;
    final doc = await ref.watch(hrRepositoryProvider).getDocument(documentId);
    final content = doc['fileContent'] as String?;
    if (content == null || content.isEmpty) return null;
    return base64Decode(content);
  },
);
