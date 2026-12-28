import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/school_doctor/data/school_doctor_repository.dart';

final schoolDoctorProfilesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listProfiles());
final schoolDoctorVisitsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listVisits());
final schoolDoctorSickBayProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listSickBay());
final schoolDoctorReferralsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listReferrals());
final schoolDoctorMedicalLeaveProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listMedicalLeave());
final schoolDoctorMedicationInventoryProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listMedicationInventory());
final schoolDoctorMedicationAdminProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listMedicationAdmin());
final schoolDoctorEmergenciesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listEmergencies());
final schoolDoctorScreeningsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listScreenings());
final schoolDoctorChronicProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listChronicConditions());
final schoolDoctorSportsClearanceProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listSportsClearance());
final schoolDoctorCommunicationsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) => ref.watch(schoolDoctorRepositoryProvider).listCommunications());
final schoolDoctorReportsProvider = FutureProvider<Map<String, dynamic>>((ref) => ref.watch(schoolDoctorRepositoryProvider).loadReports());
