import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/administration/data/school_user_repository.dart';
import 'package:school_erp_app/src/features/administration/providers/school_admin_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/widgets/copyable_credentials_dialog.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

List<String> _dialogStringList(dynamic value) {
  if (value is List) return value.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList();
  if (value is String && value.trim().isNotEmpty) return [value.trim()];
  return const [];
}

List<DropdownMenuItem<String>> _roleDropdownItems(
  List<Map<String, dynamic>> roleOptions,
  String? selected,
) {
  final labels = <String, String>{};
  for (final role in roleOptions) {
    final code = role['code']?.toString();
    if (code == null || code.isEmpty) continue;
    labels[code] = role['label']?.toString() ?? code;
  }
  if (selected != null && selected.isNotEmpty && !labels.containsKey(selected)) {
    labels[selected] = selected;
  }
  return labels.entries
      .map((entry) => DropdownMenuItem(value: entry.key, child: Text(entry.value)))
      .toList();
}

class SchoolStaffAccountsPage extends ConsumerWidget {
  const SchoolStaffAccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.ssaPageTitle,
      subtitle: l10n.ssaPageSubtitle,
      actions: [
        OutlinedButton.icon(
          onPressed: () => context.push('/school-admin/staff-accounts/create'),
          icon: const Icon(Icons.person_add_outlined, size: 18),
          label: Text(l10n.localeName.startsWith('sw') ? 'Unda akaunti ya HR' : 'Create HR account'),
        ),
        FilledButton.icon(
          onPressed: () => context.push('/school-admin/staff-accounts/assign-profiles'),
          icon: const Icon(Icons.assignment_ind_outlined, size: 18),
          label: Text(l10n.ssaAssignProfiles),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stacked = constraints.maxWidth < 960;
          final logins = _SchoolLoginsPanel(onRefresh: () => invalidateStaffAccountLists(ref));
          final pending = _PendingProfilesPanel(onRefresh: () => invalidateStaffAccountLists(ref));
          if (stacked) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: logins),
                const SizedBox(height: AppSpacing.lg),
                Expanded(flex: 2, child: pending),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: logins),
              const SizedBox(width: AppSpacing.lg),
              Expanded(flex: 2, child: pending),
            ],
          );
        },
      ),
    );
  }
}

class PendingStaffLoginsSection extends ConsumerWidget {
  const PendingStaffLoginsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(pendingStaffProfilesProvider);
    return async.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text(apiErrorMessage(e)),
      data: (items) {
        if (items.isEmpty) return Text(l10n.ssaAllHrEmployeesAssigned);
        return Column(
          children: items
              .take(5)
              .map(
                (e) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(e['fullName']?.toString() ?? ''),
                  subtitle: Text(e['email']?.toString() ?? ''),
                  trailing: TextButton(
                    onPressed: () => context.push('/school-admin/staff-accounts/assign-profiles'),
                    child: Text(l10n.ssaAssign),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _PendingProfilesPanel extends ConsumerWidget {
  const _PendingProfilesPanel({required this.onRefresh});
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(pendingStaffProfilesProvider);
    return ErpSectionCard(
      expand: true,
      title: l10n.ssaAwaitingLoginTitle,
      subtitle: l10n.ssaAwaitingLoginSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.couldNotLoadData, error: e, action: TextButton(onPressed: onRefresh, child: Text(l10n.retry))),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(title: l10n.ssaNoPendingProfiles, message: l10n.ssaEveryHrEmployeeLinked);
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final e = items[i];
              return ListTile(
                title: Text(e['fullName']?.toString() ?? ''),
                subtitle: Text('${e['email'] ?? ''} · ${e['departmentName'] ?? e['roleId'] ?? ''}'),
                trailing: TextButton(
                  onPressed: () => showAssignLoginDialog(context, ref, e, onSuccess: onRefresh),
                  child: Text(l10n.ssaAssignLogin),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _SchoolLoginsPanel extends ConsumerStatefulWidget {
  const _SchoolLoginsPanel({required this.onRefresh});
  final VoidCallback onRefresh;

  @override
  ConsumerState<_SchoolLoginsPanel> createState() => _SchoolLoginsPanelState();
}

class _SchoolLoginsPanelState extends ConsumerState<_SchoolLoginsPanel> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(schoolUsersListProvider);
    return ErpSectionCard(
      expand: true,
      title: l10n.ssaSchoolLoginsTitle,
      subtitle: l10n.ssaSchoolLoginsSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.ssaCouldNotLoadLogins, error: e, action: TextButton(onPressed: widget.onRefresh, child: Text(l10n.retry))),
        data: (users) {
          final filtered = users.where((u) {
            if (_query.trim().isEmpty) return true;
            final q = _query.trim().toLowerCase();
            final hay = '${u['fullName']} ${u['email']} ${u['roles']} ${u['primaryRole']}'.toLowerCase();
            return hay.contains(q);
          }).toList();
          if (users.isEmpty) {
            return ErpEmptyState(title: l10n.ssaNoStaffLogins, message: l10n.ssaNoStaffLoginsMessage);
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: l10n.ssaSearchAccounts,
                  hintText: l10n.ssaSearchAccountsHint,
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(l10n.ssaAccountsCount(filtered.length), style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: ListView.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) => _SchoolLoginTile(user: filtered[i], onRefresh: widget.onRefresh),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SchoolLoginTile extends ConsumerWidget {
  const _SchoolLoginTile({required this.user, required this.onRefresh});
  final Map<String, dynamic> user;
  final VoidCallback onRefresh;

  static List<String> _stringList(dynamic value) {
    if (value is List) return value.map((e) => e?.toString() ?? '').where((e) => e.isNotEmpty).toList();
    if (value is String && value.trim().isNotEmpty) return [value.trim()];
    return const [];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final roles = _stringList(user['roles']);
    final isSelf = session?.userId == user['id']?.toString();
    final isSuperAdmin = roles.contains(UserRole.superAdmin.name);
    final isSchoolAdmin = roles.contains(UserRole.administration.name);
    final canDelete = !isSelf && !isSuperAdmin && !isSchoolAdmin;
    final canEditRoles = !isSuperAdmin && !isSchoolAdmin;
    final primary = user['primaryRole']?.toString() ?? '';
    final additional = _stringList(user['additionalRoles']).join(', ');
    final modules = _stringList(user['extraModuleAccess']).join(', ');
    final subtitleParts = <String>[user['email']?.toString() ?? ''];
    if (primary.isNotEmpty) subtitleParts.add(l10n.ssaPrimaryRoleValue(primary));
    if (additional.isNotEmpty) subtitleParts.add(l10n.ssaExtraRolesValue(additional));
    if (modules.isNotEmpty) subtitleParts.add(l10n.ssaModulesValue(modules));
    if (user['employeeId'] != null) subtitleParts.add(l10n.ssaHrEmployeeValue('${user['employeeId']}'));

    return ListTile(
      title: Text(user['fullName']?.toString() ?? l10n.ssaUnnamedAccount),
      subtitle: Text(
        subtitleParts.join(' · '),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Wrap(
        spacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (isSelf) Chip(label: Text(l10n.ssaYou), visualDensity: VisualDensity.compact),
          if (isSchoolAdmin) Chip(label: Text(l10n.ssaSchoolAdmin), visualDensity: VisualDensity.compact),
          if (isSuperAdmin) Chip(label: Text(l10n.ssaPlatform), visualDensity: VisualDensity.compact),
          if (user['mustChangePassword'] == true)
            Chip(label: Text(l10n.ssaTempPassword), visualDensity: VisualDensity.compact),
          if (user['isActive'] == false)
            Chip(label: Text(l10n.ssaInactive, style: TextStyle(color: Theme.of(context).colorScheme.error)), visualDensity: VisualDensity.compact),
          TextButton(
            onPressed: () => showEditAccountDialog(
              context,
              ref,
              user,
              canEditRoles: canEditRoles,
              onSuccess: onRefresh,
            ),
            child: Text(l10n.editLabel),
          ),
          if (canDelete)
            IconButton(
              tooltip: l10n.ssaRemoveLogin,
              icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
              onPressed: () => _confirmDelete(context, ref),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final name = user['fullName']?.toString() ?? l10n.ssaThisUser;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.ssaRemoveStaffLoginQuestion),
        content: Text(l10n.ssaRemoveLoginBody(name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.ssaRemoveLogin),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    try {
      final result = await ref.read(schoolUserRepositoryProvider).deleteSchoolStaffAccount(user['id'] as String);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message']?.toString() ?? l10n.ssaLoginRemoved)),
        );
        onRefresh();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(apiErrorMessage(e)), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }
}

Future<void> showEditAccountDialog(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> user, {
  required bool canEditRoles,
  required VoidCallback onSuccess,
}) async {
  Map<String, dynamic> fresh = user;
  try {
    fresh = await ref.read(schoolUserRepositoryProvider).getSchoolUser(user['id'] as String);
  } catch (_) {
    fresh = user;
  }

  final options = await ref.read(extraAccessOptionsProvider.future);
  final roleOptions = (options['roles'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  final moduleOptions = (options['modules'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

  final allowedModuleCodes = moduleOptions
      .map((m) => m['code']?.toString())
      .whereType<String>()
      .where((c) => c.isNotEmpty)
      .toSet();
  final allowedRoleCodes = roleOptions
      .map((r) => r['code']?.toString())
      .whereType<String>()
      .where((c) => c.isNotEmpty)
      .toSet();

  var primaryRole = fresh['primaryRole']?.toString();
  if (primaryRole == null || primaryRole.isEmpty) {
    final roles = _dialogStringList(fresh['roles']);
    primaryRole = roles.isNotEmpty ? roles.first : null;
  }
  if (primaryRole != null && primaryRole.isNotEmpty && !allowedRoleCodes.contains(primaryRole)) {
    allowedRoleCodes.add(primaryRole);
  }
  final additional = {
    ..._dialogStringList(fresh['additionalRoles']).where(allowedRoleCodes.contains),
  }..remove(primaryRole);
  final modules = {
    ..._dialogStringList(fresh['extraModuleAccess']).where(allowedModuleCodes.contains),
  };

  final fullNameController = TextEditingController(text: fresh['fullName']?.toString() ?? '');
  final emailController = TextEditingController(text: fresh['email']?.toString() ?? '');
  final tempPasswordController = TextEditingController();
  var resetPassword = false;

  if (!context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;

  await showDialog<void>(
    context: context,
    builder: (ctx) {
      var saving = false;
      String? errorMessage;

      return StatefulBuilder(
        builder: (ctx, setState) {
          Future<void> saveAccount() async {
            if (saving) return;
            final userId = fresh['id']?.toString() ?? '';
            if (userId.isEmpty) {
              setState(() => errorMessage = l10n.ssaAccountIdMissing);
              return;
            }
            if (canEditRoles && (primaryRole == null || primaryRole!.isEmpty)) {
              setState(() => errorMessage = l10n.ssaChoosePrimaryRoleBeforeSaving);
              return;
            }

            setState(() {
              saving = true;
              errorMessage = null;
            });

            try {
              final repo = ref.read(schoolUserRepositoryProvider);
              final accountBody = <String, dynamic>{
                'fullName': fullNameController.text.trim(),
                'email': emailController.text.trim(),
              };
              if (resetPassword) {
                accountBody['temporaryPassword'] = tempPasswordController.text.trim();
              }
              final accountResult = await repo.updateSchoolStaffAccount(userId, accountBody);
              if (canEditRoles && primaryRole != null) {
                await repo.updateUserAccess(
                  userId,
                  {
                    'primaryRole': primaryRole,
                    'additionalRoles': additional
                        .where((code) => code != primaryRole && allowedRoleCodes.contains(code))
                        .toList(),
                    'extraModuleAccess': modules.where(allowedModuleCodes.contains).toList(),
                  },
                );
              }

              if (!ctx.mounted) return;
              Navigator.pop(ctx);
              onSuccess();

              if (accountResult['temporaryPassword'] != null) {
                await showCopyableCredentialsDialog(
                  context: context,
                  title: l10n.ssaTemporaryPasswordTitle,
                  message: l10n.ssaSetTemporaryPasswordHint,
                  temporaryPassword: '${accountResult['temporaryPassword']}',
                );
              } else {
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(resetPassword ? l10n.ssaTemporaryPasswordUpdated : l10n.ssaAccountUpdated),
                  ),
                );
              }
            } catch (e) {
              if (!ctx.mounted) return;
              setState(() {
                saving = false;
                errorMessage = apiErrorMessage(e);
              });
            }
          }

          return AlertDialog(
          title: Text(l10n.ssaAccountTitle('${fresh['fullName']}')),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (errorMessage != null) ...[
                    Material(
                      color: Theme.of(ctx).colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          errorMessage!,
                          style: TextStyle(color: Theme.of(ctx).colorScheme.onErrorContainer),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Text(l10n.ssaAccountIdValue('${fresh['id']}'), style: Theme.of(ctx).textTheme.bodySmall),
                  if (fresh['employeeId'] != null)
                    Text(l10n.ssaHrEmployeeValue('${fresh['employeeId']}'), style: Theme.of(ctx).textTheme.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  Text(l10n.ssaAccountDetails, style: Theme.of(ctx).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  TextField(
                    controller: fullNameController,
                    decoration: InputDecoration(labelText: l10n.ssaFullName),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(labelText: l10n.ssaLoginEmail),
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.password, style: Theme.of(ctx).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: resetPassword,
                    title: Text(l10n.ssaSetTemporaryPassword),
                    subtitle: Text(l10n.ssaSetTemporaryPasswordHint),
                    onChanged: (checked) => setState(() => resetPassword = checked == true),
                  ),
                  if (resetPassword) ...[
                    const SizedBox(height: AppSpacing.sm),
                    TextField(
                      controller: tempPasswordController,
                      decoration: InputDecoration(
                        labelText: l10n.ssaTemporaryPasswordOptional,
                        helperText: l10n.ssaLeaveEmptyGenerateSecure,
                      ),
                      obscureText: true,
                      autocorrect: false,
                    ),
                  ],
                  if (canEditRoles) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.ssaAccess, style: Theme.of(ctx).textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<String>(
                      initialValue: primaryRole,
                      decoration: InputDecoration(labelText: l10n.ssaPrimaryRole),
                      items: _roleDropdownItems(roleOptions, primaryRole),
                      onChanged: saving ? null : (v) => setState(() => primaryRole = v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.ssaAdditionalRoles, style: Theme.of(ctx).textTheme.titleSmall),
                    ...roleOptions.where((r) => r['code'] != primaryRole).map(
                          (r) => CheckboxListTile(
                            value: additional.contains(r['code']),
                            title: Text(r['label']?.toString() ?? '${r['code']}'),
                            onChanged: (checked) {
                              setState(() {
                                final code = r['code'] as String;
                                if (checked == true) {
                                  additional.add(code);
                                } else {
                                  additional.remove(code);
                                }
                              });
                            },
                          ),
                        ),
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.ssaExtraModuleAccess, style: Theme.of(ctx).textTheme.titleSmall),
                    ...moduleOptions.map(
                      (m) => CheckboxListTile(
                        value: modules.contains(m['code']),
                        title: Text(m['label']?.toString() ?? '${m['code']}'),
                        onChanged: (checked) {
                          setState(() {
                            final code = m['code'] as String;
                            if (checked == true) {
                              modules.add(code);
                            } else {
                              modules.remove(code);
                            }
                          });
                        },
                      ),
                    ),
                  ] else ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.ssaRolesModulesLockedHint,
                      style: Theme.of(ctx).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: saving || (canEditRoles && (primaryRole == null || primaryRole!.isEmpty))
                  ? null
                  : saveAccount,
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.save),
            ),
          ],
        );
      },
    );
    },
  );

  fullNameController.dispose();
  emailController.dispose();
  tempPasswordController.dispose();
}

Future<void> showAssignLoginDialog(
  BuildContext context,
  WidgetRef ref,
  Map<String, dynamic> employee, {
  required VoidCallback onSuccess,
}) async {
  final options = await ref.read(extraAccessOptionsProvider.future);
  final roleOptions = (options['roles'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  final moduleOptions = (options['modules'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

  var primaryRole = employee['roleId']?.toString();
  final modules = <String>{};
  final emailController = TextEditingController(text: employee['email']?.toString() ?? '');
  final phoneController = TextEditingController(text: employee['phone']?.toString() ?? '');
  final tempPasswordController = TextEditingController();

  if (!context.mounted) return;
  final l10n = context.l10n;

  final isSw = context.l10n.localeName.startsWith('sw');
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(l10n.ssaAssignLoginTitle('${employee['fullName']}')),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSw ? 'Taarifa kutoka HR' : 'Details from HR',
                        style: Theme.of(ctx).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text('${employee['fullName'] ?? ''} · ${employee['employeeNumber'] ?? ''}'),
                      if ('${employee['departmentName'] ?? ''}'.isNotEmpty || '${employee['roleId'] ?? ''}'.isNotEmpty)
                        Text(
                          '${employee['departmentName'] ?? 'HR'} · ${employee['roleId'] ?? ''}',
                          style: Theme.of(ctx).textTheme.bodySmall,
                        ),
                      if ('${employee['email'] ?? ''}'.isNotEmpty)
                        Text('${employee['email']}', style: Theme.of(ctx).textTheme.bodySmall),
                      if ('${employee['phone'] ?? ''}'.isNotEmpty)
                        Text('${employee['phone']}', style: Theme.of(ctx).textTheme.bodySmall),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: l10n.ssaLoginEmail),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number (for SMS credentials)',
                    hintText: '0712345678 or +255712345678',
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: tempPasswordController,
                  decoration: InputDecoration(
                    labelText: l10n.ssaTemporaryPasswordOptional,
                    helperText: l10n.ssaLeaveEmptyAutoGenerate,
                  ),
                  obscureText: true,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: primaryRole,
                  decoration: InputDecoration(labelText: l10n.ssaPrimaryRole),
                  items: roleOptions
                      .map(
                        (r) => DropdownMenuItem(
                          value: r['code'] as String?,
                          child: Text(r['label']?.toString() ?? '${r['code']}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => primaryRole = v),
                ),
                ...moduleOptions.map(
                  (m) => CheckboxListTile(
                    value: modules.contains(m['code']),
                    title: Text(m['label']?.toString() ?? '${m['code']}'),
                    onChanged: (checked) {
                      setState(() {
                        final code = m['code'] as String;
                        if (checked == true) {
                          modules.add(code);
                        } else {
                          modules.remove(code);
                        }
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: primaryRole == null
                ? null
                : () async {
                    try {
                      final body = <String, dynamic>{
                        'email': emailController.text.trim(),
                        if (phoneController.text.trim().isNotEmpty) 'phone': phoneController.text.trim(),
                        'role': primaryRole,
                        'extraModuleAccess': modules.toList(),
                      };
                      if (tempPasswordController.text.trim().isNotEmpty) {
                        body['temporaryPassword'] = tempPasswordController.text.trim();
                      }
                      final result = await ref.read(schoolUserRepositoryProvider).assignEmployeeProfile(
                            employee['id'] as String,
                            body,
                          );
                      if (ctx.mounted) Navigator.pop(ctx);
                      onSuccess();
                      final account = result['userAccount'] as Map<String, dynamic>?;
                      if (ctx.mounted && account != null && account['temporaryPassword'] != null) {
                        await showCopyableCredentialsDialog(
                          context: ctx,
                          title: l10n.ssaLoginCreated,
                          message: l10n.ssaTemporaryPasswordTitle,
                          email: '${account['email'] ?? ''}',
                          temporaryPassword: '${account['temporaryPassword']}',
                        );
                      }
                    } catch (e) {
                      if (ctx.mounted) {
                        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
                      }
                    }
                  },
            child: Text(l10n.ssaAssign),
          ),
        ],
      ),
    ),
  );

  emailController.dispose();
  phoneController.dispose();
  tempPasswordController.dispose();
}

class CreateStaffAccountPage extends ConsumerStatefulWidget {
  const CreateStaffAccountPage({super.key});

  @override
  ConsumerState<CreateStaffAccountPage> createState() => _CreateStaffAccountPageState();
}

/// Backward-compatible alias.
typedef CreateHrAccountPage = CreateStaffAccountPage;

class _CreateStaffAccountPageState extends ConsumerState<CreateStaffAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  String _role = 'hrStaff';
  bool _submitting = false;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validatePassword(String? value) {
    final password = (value ?? '').trim();
    if (password.isEmpty) return null;
    if (password.length < 8) return context.l10n.ssaPasswordTooShort;
    if (!password.contains(RegExp(r'[A-Z]'))) return context.l10n.ssaPasswordNeedsUpper;
    if (!password.contains(RegExp(r'[a-z]'))) return context.l10n.ssaPasswordNeedsLower;
    if (!password.contains(RegExp(r'[0-9]'))) return context.l10n.ssaPasswordNeedsDigit;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isSw = l10n.localeName.startsWith('sw');
    return ErpPageScaffold(
      title: isSw ? 'Unda akaunti ya HR' : 'Create HR account',
      subtitle: isSw
          ? 'Msimamizi wa Shule huunda akaunti ya Afisa Rasilimali Watu (HR) pekee kwanza. Wafanyakazi wengine huongezwa na HR kisha akaunti zao huundwa kutoka Maombi Yanayosubiri.'
          : 'School Administrator creates only the HR Officer account first. All other staff must be added by HR and provisioned from Pending HR Profiles.',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.35),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline, size: 20),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          isSw
                              ? 'Akaunti za wafanyakazi wengine huundwa baada ya HR kuwasajili kwenye mfumo na kutuma ombi linalosubiri.'
                              : 'Other staff logins are created only after HR registers the employee and sends a pending account request.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _fullName,
                decoration: InputDecoration(labelText: l10n.ssaFullName),
                textCapitalization: TextCapitalization.words,
                validator: (v) => v == null || v.trim().isEmpty ? l10n.requiredField : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _email,
                decoration: InputDecoration(labelText: l10n.email),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  final email = v?.trim() ?? '';
                  if (email.isEmpty) return l10n.ssaValidEmailRequired;
                  if (!email.contains('@') || !email.contains('.')) return l10n.ssaValidEmailRequired;
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number (for SMS credentials)',
                  hintText: '0712345678 or +255712345678',
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: InputDecoration(labelText: l10n.ssaPrimaryRole),
                items: const [
                  DropdownMenuItem(value: 'hrStaff', child: Text('HR officer (hrStaff)')),
                ],
                onChanged: null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _password,
                decoration: InputDecoration(
                  labelText: l10n.ssaTemporaryPasswordOptional,
                  helperText: l10n.ssaLeaveEmptyAutoGenerate,
                ),
                obscureText: true,
                validator: _validatePassword,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.ssaCreateAccount),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    try {
      final l10n = context.l10n;
      final body = <String, dynamic>{
        'fullName': _fullName.text.trim(),
        'email': _email.text.trim(),
        if (_phone.text.trim().isNotEmpty) 'phone': _phone.text.trim(),
        'role': _role,
      };
      if (_password.text.trim().isNotEmpty) body['temporaryPassword'] = _password.text.trim();
      final created = await ref.read(schoolUserRepositoryProvider).createStaffUser(body);
      if (!mounted) return;
      final tempPassword = created['temporaryPassword']?.toString() ?? '';
      await showCopyableCredentialsDialog(
        context: context,
        title: l10n.ssaAccountCreated,
        message: l10n.ssaTemporaryPasswordTitle,
        email: '${created['email'] ?? ''}',
        temporaryPassword: tempPassword.isNotEmpty ? tempPassword : null,
        onDone: () => context.pop(),
      );
      invalidateStaffAccountLists(ref);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}

class AssignEmployeeProfilesPage extends ConsumerWidget {
  const AssignEmployeeProfilesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(pendingStaffProfilesProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.ssaAssignProfiles,
      subtitle: l10n.ssaAssignProfilesSubtitle,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: l10n.ssaCouldNotLoadEmployees, error: e),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(title: l10n.ssaNoEmployeesAwaitingLogin, message: l10n.ssaAllHrRecordsLinked);
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final e = items[i];
              return ErpSectionCard(
                title: e['fullName']?.toString() ?? '',
                subtitle: e['email']?.toString(),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton(
                    onPressed: () => showAssignLoginDialog(
                      context,
                      ref,
                      e,
                      onSuccess: () => invalidateStaffAccountLists(ref),
                    ),
                    child: Text(l10n.ssaAssignLogin),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
