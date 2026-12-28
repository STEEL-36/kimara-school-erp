import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/administration/data/school_user_repository.dart';

final schoolAdminOverviewProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(schoolUserRepositoryProvider).administrationOverview();
});

final schoolUsersListProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(schoolUserRepositoryProvider).listSchoolUsers();
});

final pendingStaffProfilesProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(schoolUserRepositoryProvider).listPendingProfiles();
});

final extraAccessOptionsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(schoolUserRepositoryProvider).extraAccessOptions();
});

void invalidateStaffAccountLists(WidgetRef ref) {
  ref
    ..invalidate(schoolUsersListProvider)
    ..invalidate(pendingStaffProfilesProvider)
    ..invalidate(schoolAdminOverviewProvider);
}
