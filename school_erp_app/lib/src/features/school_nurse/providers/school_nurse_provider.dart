import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/school_nurse/data/school_nurse_repository.dart';

final schoolNurseProfilesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listProfiles());
final schoolNurseVisitsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listVisits());
final schoolNurseSickBayProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listSickBay());
final schoolNurseMedicationInventoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listMedicationInventory());
final schoolNurseMedicationAdminProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listMedicationAdmin());
final schoolNurseChronicProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listChronicConditions());
final schoolNurseReferralsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listReferrals());
final schoolNurseMedicalLeaveProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listMedicalLeave());
final schoolNurseEmergenciesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listEmergencies());
final schoolNurseCommunicationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolNurseRepositoryProvider).listCommunications());
final schoolNurseDailyLogProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(schoolNurseRepositoryProvider).loadDailyLog());
