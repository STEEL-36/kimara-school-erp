import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/discipline_officer/data/discipline_officer_repository.dart';

final disciplineOfficerCasesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listCases());
final disciplineOfficerWarningsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listWarnings());
final disciplineOfficerSuspensionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listSuspensions());
final disciplineOfficerExpulsionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listExpulsions());
final disciplineOfficerReferralsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listReferrals());
final disciplineOfficerCommunicationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listCommunications());
final disciplineOfficerPositiveConductProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listPositiveConduct());
final disciplineOfficerRulesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).listRules());
final disciplineOfficerReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(disciplineOfficerRepositoryProvider).loadReports());

final disciplineOfficerStudentBehaviorProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, studentId) async {
  if (studentId.trim().isEmpty) return {};
  return ref.watch(disciplineOfficerRepositoryProvider).loadStudentBehavior(studentId.trim());
});
