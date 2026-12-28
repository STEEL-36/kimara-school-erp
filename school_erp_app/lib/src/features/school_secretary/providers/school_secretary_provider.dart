import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/school_secretary/data/school_secretary_repository.dart';

final schoolSecretaryStudentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listStudents());
final schoolSecretaryStaffProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listStaff());
final schoolSecretaryCorrespondenceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listCorrespondence());
final schoolSecretaryMeetingsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listMeetings());
final schoolSecretaryVisitorsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listVisitors());
final schoolSecretaryDocumentsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listDocuments());
final schoolSecretaryCertificatesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listCertificates());
final schoolSecretaryCommunicationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listCommunications());
final schoolSecretaryAdmissionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).listAdmissions());
final schoolSecretaryReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(schoolSecretaryRepositoryProvider).loadReports());
