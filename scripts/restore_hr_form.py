import json

path = r"C:\Users\Dell\.cursor\projects\e-dello\agent-transcripts\317087e2-1b30-48d4-914f-b7053bb5b5b1\317087e2-1b30-48d4-914f-b7053bb5b5b1.jsonl"
out = r"e:\dello\school_erp_app\lib\src\features\hr\presentation\hr_employee_form_page.dart"

list_detail = r'''import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_export_helper.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HrEmployeesPage extends ConsumerWidget {
  const HrEmployeesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(hrEmployeesProvider);
    return ErpPageScaffold(
      title: 'Employees',
      subtitle: 'Register and manage school staff records.',
      showBack: true,
      scrollable: false,
      actions: [
        FilledButton.icon(
          onPressed: () => context.go('/hr/employees/new'),
          icon: const Icon(Icons.person_add_outlined, size: 18),
          label: const Text('Add employee'),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: 'Could not load employees',
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(hrEmployeesProvider), child: const Text('Retry')),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: 'No employees yet',
              message: 'Add the first staff member to start HR records.',
              icon: Icons.badge_outlined,
              action: FilledButton(onPressed: () => context.go('/hr/employees/new'), child: const Text('Add employee')),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final e = items[index];
              final id = e['id']?.toString() ?? '';
              final name = e['fullName']?.toString() ?? e['name']?.toString() ?? 'Employee';
              final number = e['employeeNumber']?.toString() ?? '';
              final dept = e['departmentName']?.toString() ?? e['department']?.toString() ?? '';
              final role = e['roleId']?.toString() ?? '';
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text(name.isNotEmpty ? name[0].toUpperCase() : '?')),
                  title: Text(name),
                  subtitle: Text([number, dept, role].where((s) => s.isNotEmpty).join(' · ')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: id.isEmpty ? null : () => context.go('/hr/employees/$id'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class HrEmployeeDetailPage extends ConsumerWidget {
  const HrEmployeeDetailPage({super.key, required this.employeeId});
  final String employeeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(hrEmployeeProvider(employeeId));
    return async.when(
      loading: () => const ErpPageScaffold(title: 'Employee', showBack: true, scrollable: false, child: Center(child: CircularProgressIndicator())),
      error: (e, _) => ErpPageScaffold(
        title: 'Employee',
        showBack: true,
        scrollable: false,
        child: ErpEmptyState(
          title: 'Could not load employee',
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(hrEmployeeProvider(employeeId)), child: const Text('Retry')),
        ),
      ),
      data: (employee) {
        final name = employee['fullName']?.toString() ?? employee['name']?.toString() ?? 'Employee';
        final summary = employee['summaryCard'] as Map<String, dynamic>? ?? employee;
        return ErpPageScaffold(
          title: name,
          subtitle: employee['employeeNumber']?.toString(),
          showBack: true,
          scrollable: false,
          actions: [
            IconButton(
              tooltip: 'Export',
              onPressed: () => showHrExportFormatMenu(
                context,
                onSelected: (format) => exportHrEmployee(ref, context, employeeId: employeeId, format: format),
              ),
              icon: const Icon(Icons.download_outlined),
            ),
            FilledButton.icon(
              onPressed: () => context.go('/hr/employees/$employeeId/edit'),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Edit'),
            ),
          ],
          child: ListView(
            children: [
              ErpSectionCard(
                title: 'Summary',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final entry in summary.entries)
                      if (!{'id', 'schoolId'}.contains(entry.key) && entry.value != null && '$entry.value'.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 160, child: Text('${entry.key}', style: const TextStyle(fontWeight: FontWeight.w600))),
                              Expanded(child: Text('${entry.value}')),
                            ],
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

'''

with open(path, encoding="utf-8") as f:
    for line in f:
        if "hr_employee_form_page.dart" not in line or "TabController" not in line:
            continue
        obj = json.loads(line)
        for block in obj["message"]["content"]:
            if block.get("type") != "tool_use" or block.get("name") != "Write":
                continue
            content = block["input"]["contents"]
            old = "        final next = await repo.nextEmployeeNumber();\n        _employeeNumber.text = next['employeeNumber'] as String? ?? '';"
            new = "        _employeeNumber.text = await repo.nextEmployeeNumber();"
            content = content.replace(old, new)
            content = content.replace(
                "        context.pop();",
                "        context.go(widget.isEdit ? '/hr/employees/${widget.employeeId}' : '/hr/employees');",
            )
            if "hr_export_helper" not in content and "hr_employee_form_page" in block["input"]["path"]:
                pass
            with open(out, "w", encoding="utf-8") as o:
                o.write(list_detail)
                o.write("\n")
                o.write(content)
            print("Restored form:", len(content), "chars")
            raise SystemExit(0)

raise SystemExit("Form not found in transcript")
