import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_streams_dropdown.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/features/finance/providers/finance_provider.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_finance_assignment_fields.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/services/modules/modules_repository.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Role queue: academic master, head driver, or matron accepts & assigns new students.
class StudentPendingAssignmentsPage extends ConsumerWidget {
  const StudentPendingAssignmentsPage({super.key, required this.area});
  final StudentAssignmentArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final pending = ref.watch(pendingAssignmentsProvider(area));
    return ErpPageScaffold(
      title: area.title,
      subtitle: area.subtitle,
      showBack: true,
      scrollBody: false,
      child: pending.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: l10n.spaCouldNotLoadQueue,
          error: e,
          icon: Icons.error_outline,
          action: FilledButton(onPressed: () => ref.invalidate(pendingAssignmentsProvider(area)), child: Text(l10n.retry)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: switch (area) {
                StudentAssignmentArea.academic => l10n.spaNoPendingAdmissions,
                StudentAssignmentArea.boardingDormitory => l10n.spaNoPendingBoardingAdmissions,
                StudentAssignmentArea.transport => l10n.spaNoPendingTransportAdmissions,
                StudentAssignmentArea.finance => l10n.spaNoPendingFeeAssignments,
                StudentAssignmentArea.boardingBed => l10n.spaNoPendingRoomAssignments,
              },
              message: switch (area) {
                StudentAssignmentArea.academic => l10n.spaEmptyAcademicMessage,
                StudentAssignmentArea.boardingDormitory => l10n.spaEmptyBoardingDormitoryMessage,
                StudentAssignmentArea.transport => l10n.spaEmptyTransportMessage,
                StudentAssignmentArea.finance => l10n.spaEmptyFinanceMessage,
                StudentAssignmentArea.boardingBed => l10n.spaEmptyBoardingBedMessage,
              },
              icon: Icons.task_alt_outlined,
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final student = items[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(student.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('${student.admissionNo} · ${student.className} ${student.streamName}'),
                      Text('${l10n.statusLabel}: ${student.studentStatus.replaceAll('_', ' ')}'),
                      Text('${l10n.typeLabel}: ${AdmissionOptions.studentTypeLabels[student.studentType] ?? student.studentType}'),
                      if (student.transportRequired)
                        Text(l10n.spaRequestedRoutePickup(student.route ?? '—', student.pickupPoint ?? '—')),
                      if (area == StudentAssignmentArea.boardingBed && student.assignedDormitory != null)
                        Text(l10n.spaDormitoryValue(student.assignedDormitory!)),
                    ],
                  ),
                  trailing: FilledButton(
                    onPressed: () => _openAssignDialog(context, ref, student),
                    child: Text(area.confirmButtonLabel),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _openAssignDialog(BuildContext context, WidgetRef ref, StudentDetail student) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => _AssignmentDialog(area: area, student: student),
    );
    if (ok == true && context.mounted) {
      ref.invalidate(pendingAssignmentsProvider(area));
      ref.invalidate(studentsProvider);
      ref.invalidate(studentDetailProvider(student.id));
      final message = switch (area) {
        StudentAssignmentArea.academic when student.studentType == 'BOARDING' =>
          context.l10n.spaForwardedHeadMatron,
        StudentAssignmentArea.academic when student.transportRequired =>
          context.l10n.spaForwardedHeadDriver,
        StudentAssignmentArea.academic =>
          context.l10n.spaForwardedAccounts,
        StudentAssignmentArea.boardingDormitory =>
          context.l10n.spaDormitoryForwardedMatron,
        StudentAssignmentArea.boardingBed =>
          context.l10n.spaBedForwardedAccounts,
        StudentAssignmentArea.transport =>
          context.l10n.spaTransportForwardedAccounts,
        StudentAssignmentArea.finance => context.l10n.spaFeesAssignedActive,
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

class _AssignmentDialog extends ConsumerStatefulWidget {
  const _AssignmentDialog({required this.area, required this.student});
  final StudentAssignmentArea area;
  final StudentDetail student;

  @override
  ConsumerState<_AssignmentDialog> createState() => _AssignmentDialogState();
}

class _AssignmentDialogState extends ConsumerState<_AssignmentDialog> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  String _className = '';
  String _streamName = AdmissionOptions.streams.first;
  String? _routeName;
  String? _vehiclePlate;
  String? _driverName;
  final _pickupCtrl = TextEditingController();
  String? _dormitory;
  final _roomCtrl = TextEditingController();
  final _bedCtrl = TextEditingController();
  final _bankControlNoCtrl = TextEditingController();
  List<Map<String, dynamic>> _feeCharges = [];

  @override
  void initState() {
    super.initState();
    _className = widget.student.className.isNotEmpty ? widget.student.className : _className;
    _streamName = widget.student.streamName.isNotEmpty ? widget.student.streamName : _streamName;
    _pickupCtrl.text = widget.student.pickupPoint ?? '';
    _bankControlNoCtrl.text = widget.student.bankControlNumber ?? '';
  }

  @override
  void dispose() {
    _pickupCtrl.dispose();
    _roomCtrl.dispose();
    _bedCtrl.dispose();
    _bankControlNoCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.area != StudentAssignmentArea.finance && !_formKey.currentState!.validate()) return;
    if (widget.area == StudentAssignmentArea.finance && _feeCharges.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.spaAddFeeChargeRequired)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final session = ref.read(authSessionProvider);
      final role = session?.primaryRoleCode ?? UserRole.administration.name;
      final repo = ref.read(studentRepositoryProvider);
      switch (widget.area) {
        case StudentAssignmentArea.academic:
          await repo.assignAcademic(
            studentId: widget.student.id,
            className: _className,
            streamName: _streamName,
            roleHeader: role,
          );
        case StudentAssignmentArea.transport:
          if (_routeName == null || _vehiclePlate == null || _driverName == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.spaSelectRouteAssignedBusDriver)),
            );
            return;
          }
          await repo.assignTransport(
            studentId: widget.student.id,
            route: _routeName!,
            vehicle: _vehiclePlate!,
            driver: _driverName!,
            pickupPoint: _pickupCtrl.text.trim().isEmpty ? null : _pickupCtrl.text.trim(),
            roleHeader: role,
          );
        case StudentAssignmentArea.boardingDormitory:
          await repo.assignBoardingDormitory(
            studentId: widget.student.id,
            dormitory: _dormitory!,
            roleHeader: role,
          );
        case StudentAssignmentArea.boardingBed:
          await repo.assignBoardingBed(
            studentId: widget.student.id,
            room: _roomCtrl.text.trim(),
            bed: _bedCtrl.text.trim(),
            roleHeader: role,
          );
        case StudentAssignmentArea.finance:
          await repo.assignFinance(
            studentId: widget.student.id,
            feeCharges: _feeCharges,
            roleHeader: role,
            bankControlNumber: _bankControlNoCtrl.text.trim(),
          );
          ref.invalidate(invoicesProvider);
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.spaFailedWithError('$e'))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(switch (widget.area) {
        StudentAssignmentArea.academic => l10n.spaApproveAdmissionTitle,
        StudentAssignmentArea.transport => l10n.spaAcceptDayScholarTitle,
        StudentAssignmentArea.boardingDormitory => l10n.spaAcceptBoardingTitle,
        StudentAssignmentArea.finance => l10n.spaAcceptAssignFeesTitle,
        _ => l10n.spaAssignStudentTitle(widget.student.fullName),
      }),
      content: SizedBox(
        width: widget.area == StudentAssignmentArea.finance ? 640 : 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: switch (widget.area) {
              StudentAssignmentArea.academic => _academicFields(),
              StudentAssignmentArea.transport => _transportFields(),
              StudentAssignmentArea.boardingDormitory => _boardingDormitoryFields(),
              StudentAssignmentArea.boardingBed => _boardingBedFields(),
              StudentAssignmentArea.finance => StudentFinanceAssignmentFields(
                  student: widget.student,
                  onChargesChanged: (charges) => _feeCharges = charges,
                  onControlNumberChanged: (ctrl) => _bankControlNoCtrl.text = ctrl,
                ),
            },
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(switch (widget.area) {
                  StudentAssignmentArea.academic => l10n.spaApproveAssignAction,
                  StudentAssignmentArea.transport => widget.area.confirmButtonLabel,
                  StudentAssignmentArea.boardingDormitory => widget.area.confirmButtonLabel,
                  StudentAssignmentArea.boardingBed => widget.area.confirmButtonLabel,
                  StudentAssignmentArea.finance => widget.area.confirmButtonLabel,
                }),
        ),
      ],
    );
  }

  Widget _academicFields() {
    final l10n = context.l10n;
    final classOptions = ref.watch(admissionClassOptionsProvider);
    if (_className.isEmpty && classOptions.isNotEmpty) {
      _className = widget.student.className.isNotEmpty && classOptions.contains(widget.student.className)
          ? widget.student.className
          : classOptions.first;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${l10n.spaConfirmClassAndStream(widget.student.admissionNo)} '
          '${l10n.spaAcademicApprovalPrerequisite}',
        ),
        const SizedBox(height: AppSpacing.lg),
        AcademicClassDropdown(
          value: classOptions.contains(_className) ? _className : classOptions.firstOrNull,
          label: l10n.spaClassRequired,
          onChanged: (v) => setState(() => _className = v ?? _className),
        ),
        const SizedBox(height: AppSpacing.md),
        AcademicStreamsDropdown(
          value: _streamName,
          label: l10n.spaStreamRequired,
          onChanged: (v) => setState(() => _streamName = v ?? _streamName),
          validator: (v) => v == null || v.isEmpty ? l10n.requiredField : null,
        ),
      ],
    );
  }

  Widget _transportFields() {
    final l10n = context.l10n;
    final routesAsync = ref.watch(_routesProvider);
    final vehiclesAsync = ref.watch(_vehiclesProvider);
    return routesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text(l10n.failedWithError('$e')),
      data: (routes) {
        final vehicles = vehiclesAsync.value ?? [];
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.spaHeadDriverHelp(
                widget.student.route ?? l10n.spaNotSpecified,
                widget.student.pickupPoint ?? l10n.spaNotSpecified,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            DropdownButtonFormField<String>(
              initialValue: _routeName,
              decoration: InputDecoration(labelText: l10n.spaRouteRequired),
              items: [
                for (final r in routes)
                  DropdownMenuItem(value: r.fields['name'] as String? ?? '', child: Text(r.fields['name'] as String? ?? '')),
              ],
              onChanged: (v) {
                setState(() {
                  _routeName = v;
                  final route = routes.firstWhere((r) => r.fields['name'] == v, orElse: () => routes.first);
                  final plate = route.fields['vehicle'] as String?;
                  _vehiclePlate = plate;
                  final vehicle = vehicles.cast<ModuleListItem?>().firstWhere(
                        (vh) => vh?.fields['plate'] == plate,
                        orElse: () => null,
                      );
                  _driverName = vehicle?.fields['driver'] as String?;
                });
              },
              validator: (v) => v == null || v.isEmpty ? l10n.spaSelectRouteError : null,
            ),
            const SizedBox(height: AppSpacing.md),
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.spaBusVehicleLabel),
              child: Text(_vehiclePlate ?? l10n.spaSelectRouteFirst),
            ),
            const SizedBox(height: AppSpacing.md),
            InputDecorator(
              decoration: InputDecoration(labelText: l10n.spaDriverLabel),
              child: Text(_driverName ?? '—'),
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _pickupCtrl,
              decoration: InputDecoration(labelText: l10n.admitPickupPoint),
            ),
          ],
        );
      },
    );
  }

  Widget _boardingDormitoryFields() {
    final l10n = context.l10n;
    final dormsAsync = ref.watch(_dormitoriesProvider);
    return dormsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text(l10n.failedWithError('$e')),
      data: (dorms) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.spaHeadMatronHelp,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<String>(
            initialValue: _dormitory,
            decoration: InputDecoration(labelText: l10n.spaDormitoryRequired),
            items: [
              for (final d in dorms)
                DropdownMenuItem(value: d.fields['name'] as String? ?? '', child: Text(d.fields['name'] as String? ?? '')),
            ],
            onChanged: (v) => setState(() => _dormitory = v),
            validator: (v) => v == null || v.isEmpty ? l10n.spaSelectDormitoryError : null,
          ),
        ],
      ),
    );
  }

  Widget _boardingBedFields() {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.student.assignedDormitory != null) ...[
          InputDecorator(
            decoration: InputDecoration(labelText: l10n.spaAssignedDormitoryLabel),
            child: Text(widget.student.assignedDormitory!),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        Text(
          l10n.spaAssignRoomBedHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        TextFormField(
          controller: _roomCtrl,
          decoration: InputDecoration(labelText: l10n.spaRoomRequired),
          validator: (v) => (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
        ),
        const SizedBox(height: AppSpacing.md),
        TextFormField(
          controller: _bedCtrl,
          decoration: InputDecoration(labelText: l10n.spaBedRequired),
          validator: (v) => (v == null || v.trim().isEmpty) ? l10n.requiredField : null,
        ),
      ],
    );
  }
}

final _routesProvider = FutureProvider((ref) => ref.watch(modulesRepositoryProvider).fetchList('/api/v1/transport/routes'));
final _vehiclesProvider = FutureProvider((ref) => ref.watch(modulesRepositoryProvider).fetchList('/api/v1/transport/vehicles'));
final _dormitoriesProvider = FutureProvider((ref) => ref.watch(modulesRepositoryProvider).fetchList('/api/v1/boarding/dormitories'));
