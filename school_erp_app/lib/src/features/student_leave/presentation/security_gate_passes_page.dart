import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/student_leave/data/student_leave_repository.dart';
import 'package:school_erp_app/src/features/student_leave/providers/student_leave_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

class SecurityGatePassesPage extends ConsumerWidget {
  const SecurityGatePassesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final passesAsync = ref.watch(gatePassesProvider);

    return ErpPageScaffold(
      title: l10n.sgpGatePassesTitle,
      subtitle: l10n.sgpGatePassesSubtitle,
      child: passesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(l10n.failedWithError('$e')),
        data: (passes) {
          if (passes.isEmpty) return Text(l10n.sgpNoActiveGatePasses);
          return Column(
            children: passes
                .map(
                  (p) => Card(
                    child: ListTile(
                      title: Text('${p['gatePassNumber']} — ${p['studentName']}'),
                      subtitle: Text('${p['classLabel']} · ${p['statusLabel'] ?? p['status']}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/student-leave/${p['leaveRequestId']}'),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class SecurityGatePassActionPage extends ConsumerStatefulWidget {
  const SecurityGatePassActionPage({super.key, required this.leaveId});

  final String leaveId;

  @override
  ConsumerState<SecurityGatePassActionPage> createState() => _SecurityGatePassActionPageState();
}

class _SecurityGatePassActionPageState extends ConsumerState<SecurityGatePassActionPage> {
  final _guardian = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _guardian.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.sgpRecordGateExitTitle,
      showBack: true,
      child: Column(
        children: [
          TextField(
            controller: _guardian,
            decoration: InputDecoration(labelText: l10n.sgpGuardianVerifiedName, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    try {
                      await ref.read(studentLeaveRepositoryProvider).recordGateExit(
                            widget.leaveId,
                            guardianVerified: _guardian.text.trim(),
                          );
                      ref.invalidate(gatePassesProvider);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sgpExitRecorded)));
                        context.pop();
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l10n.failedWithError('$e'))),
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
            child: Text(l10n.sgpConfirmExit),
          ),
        ],
      ),
    );
  }
}
