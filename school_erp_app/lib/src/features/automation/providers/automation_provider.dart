import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/automation/data/automation_repository.dart';

final automationDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(automationRepositoryProvider).dashboard();
});

final automationRulesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(automationRepositoryProvider).listRules();
});

final automationRuleDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, id) async {
  return ref.watch(automationRepositoryProvider).getRule(id);
});

final automationExecutionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(automationRepositoryProvider).listExecutions();
});

final automationCatalogProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(automationRepositoryProvider).catalog();
});
