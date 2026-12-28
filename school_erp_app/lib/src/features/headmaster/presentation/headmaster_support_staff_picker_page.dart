import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/headmaster_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/headmaster/config/headmaster_support_modules.dart';
import 'package:school_erp_app/src/features/headmaster/data/headmaster_support_repository.dart';
import 'package:school_erp_app/src/features/headmaster/models/headmaster_support_session.dart';
import 'package:school_erp_app/src/features/headmaster/providers/headmaster_support_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

final _supportStaffProvider = FutureProvider.family<List<Map<String, dynamic>>, String>((ref, roleCode) {
  return ref.watch(headmasterSupportRepositoryProvider).listStaffForRole(roleCode);
});

class HeadmasterSupportStaffPickerPage extends ConsumerWidget {
  const HeadmasterSupportStaffPickerPage({super.key, required this.moduleId});

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final module = HeadmasterSupportModules.findById(moduleId);
    if (module == null || !module.requiresStaffAccount) {
      return ErpPageScaffold(
        title: l10n.supportModules,
        subtitle: l10n.supportModulesSubtitle,
        child: ErpEmptyState(
          title: l10n.brdCouldNotLoadMaintenance,
          message: 'Support module not found.',
          icon: Icons.support_agent_outlined,
        ),
      );
    }

    final roleCode = module.staffRoleCode!;
    final asyncStaff = ref.watch(_supportStaffProvider(roleCode));
    final moduleTitle = localizedHeadmasterSupportTitle(l10n, module.id);
    final roleLabel = localizedHeadmasterSupportRoleLabel(l10n, module.id);

    return ErpPageScaffold(
      title: moduleTitle,
      subtitle: 'Choose a $roleLabel account to support. No password is required.',
      child: asyncStaff.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.failedWithError(apiErrorMessage(e)),
          icon: Icons.group_off_outlined,
        ),
        data: (staff) {
          if (staff.isEmpty) {
            return ErpEmptyState(
              title: 'No staff accounts found',
              message: 'Create a $roleLabel account under Staff accounts, then return here.',
              icon: Icons.person_off_outlined,
            );
          }
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: staff.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final row = staff[index];
              final name = row['fullName'] as String? ?? 'Staff';
              final email = row['email'] as String? ?? '';
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?')),
                  title: Text(name),
                  subtitle: Text(email),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () => _startSupport(context, ref, module, row),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _startSupport(
    BuildContext context,
    WidgetRef ref,
    HeadmasterSupportModule module,
    Map<String, dynamic> staff,
  ) {
    final roleCode = module.staffRoleCode!;
    ref.read(headmasterSupportSessionProvider.notifier).state = HeadmasterSupportSession(
      moduleId: module.id,
      moduleTitle: module.title,
      moduleRoute: module.route,
      roleCode: staff['supportRole'] as String? ?? roleCode,
      staffUserId: staff['id'] as String? ?? '',
      staffFullName: staff['fullName'] as String? ?? 'Staff',
      staffEmail: staff['email'] as String? ?? '',
    );
    context.go(module.route);
  }
}
