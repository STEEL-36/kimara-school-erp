import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/features/hr/domain/hr_designations.dart';
import 'package:school_erp_app/src/features/hr/domain/leave_balance_format.dart';
import 'package:school_erp_app/src/features/hr/domain/teaching_school_level.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_export_helper.dart';
import 'package:school_erp_app/src/features/hr/providers/hr_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_driving_license.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_nida.dart';
import 'package:school_erp_app/src/shared/widgets/erp_date_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_driving_license_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_nida_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_nationality_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_phone_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/features/hr/domain/hr_document_utils.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_employee_documents_section.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_enrollment_documents_panel.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_teacher_qualification_section.dart';
import 'package:school_erp_app/src/features/hr/presentation/widgets/hr_employee_avatar.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class HrEmployeesPage extends ConsumerWidget {
  const HrEmployeesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(hrEmployeesProvider);
    return ErpPageScaffold(
      title: context.l10n.hrEmployeesTitle,
      subtitle: context.l10n.hrEmployeesSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => context.go('/hr/employees/batch'),
          icon: const Icon(Icons.upload_file_outlined, size: 18),
          label: Text(context.l10n.batchRegistration),
        ),
        FilledButton.icon(
          onPressed: () => context.go('/hr/employees/new'),
          icon: const Icon(Icons.person_add_outlined, size: 18),
          label: Text(context.l10n.hrAddEmployee),
        ),
      ],
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(
          title: context.l10n.hrCouldNotLoadEmployees,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(hrEmployeesProvider), child: Text(context.l10n.retry)),
        ),
        data: (items) {
          if (items.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.hrNoEmployeesYet,
              message: context.l10n.hrNoEmployeesMessage,
              icon: Icons.badge_outlined,
              action: FilledButton(onPressed: () => context.go('/hr/employees/new'), child: Text(context.l10n.hrAddEmployee)),
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final e = items[index];
              final id = e['id']?.toString() ?? '';
              final name = e['fullName']?.toString() ?? e['name']?.toString() ?? context.l10n.hrEmployee;
              final number = e['employeeNumber']?.toString() ?? '';
              final dept = e['departmentName']?.toString() ?? e['department']?.toString() ?? '';
              final role = e['roleId']?.toString() ?? '';
              return Card(
                child: ListTile(
                  leading: HrEmployeeAvatar(
                    fullName: name,
                    passportPhotoDocumentId: passportPhotoDocumentId(e),
                  ),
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
      loading: () => ErpPageScaffold(title: context.l10n.hrEmployee, showBack: true, scrollBody: false, child: const Center(child: CircularProgressIndicator())),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.hrEmployee,
        showBack: true,
        scrollBody: false,
        child: ErpEmptyState(
          title: context.l10n.hrCouldNotLoadEmployee,
          error: e,
          action: FilledButton(onPressed: () => ref.invalidate(hrEmployeeProvider(employeeId)), child: Text(context.l10n.retry)),
        ),
      ),
      data: (employee) {
        final name = employee['fullName']?.toString() ?? employee['name']?.toString() ?? context.l10n.hrEmployee;
        final profile = Map<String, dynamic>.from(employee['profile'] as Map? ?? const {});
        final academic = Map<String, dynamic>.from(profile['academicInfo'] as Map? ?? const {});
        final isTeaching = (profile['staffType'] as String? ?? '') == 'TEACHING';
        final documents = (employee['documents'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        return ErpPageScaffold(
          title: name,
          subtitle: employee['employeeNumber']?.toString(),
          showBack: true,
          scrollBody: false,
          actions: [
            IconButton(
              tooltip: context.l10n.hrEnrollmentConfirmation,
              onPressed: () => context.go('/hr/employees/$employeeId/enrollment-confirmation'),
              icon: const Icon(Icons.description_outlined),
            ),
            IconButton(
              tooltip: context.l10n.exportPdf,
              onPressed: () => showHrExportFormatMenu(
                context,
                onSelected: (format) => exportHrEmployee(ref, context, employeeId: employeeId, format: format),
              ),
              icon: const Icon(Icons.download_outlined),
            ),
            FilledButton.icon(
              onPressed: () => context.go('/hr/employees/$employeeId/edit'),
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: Text(context.l10n.gradingSchemesEdit),
            ),
          ],
          child: ListView(
            children: [
              ErpSectionCard(
                title: context.l10n.hrfProfileTitle,
                child: Row(
                  children: [
                    HrEmployeeAvatar(
                      fullName: name,
                      passportPhotoDocumentId: passportPhotoDocumentId(employee),
                      radius: 40,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: Theme.of(context).textTheme.titleLarge),
                          if (employee['employeeNumber'] != null)
                            Text(
                              employee['employeeNumber'].toString(),
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          if (employee['departmentName'] != null || employee['department'] != null)
                            Text(
                              employee['departmentName']?.toString() ?? employee['department']?.toString() ?? '',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.hrfPersonalTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow(context.l10n.hrfGenderLabel, employee['gender']),
                    _detailRow(context.l10n.hrfDateOfBirthLabel, employee['dateOfBirth']),
                    _detailRow(context.l10n.hrfNationalityLabel, profile['nationality']),
                    _detailRow(context.l10n.hrfMaritalStatusLabel, profile['maritalStatus']),
                    _detailRow(context.l10n.hrfNationalIdLabel, employee['nationalId']),
                    _detailRow(context.l10n.hrfAddressLabel, employee['address']),
                    _detailRow(context.l10n.hrfRegionLabel, profile['region']),
                    _detailRow(context.l10n.hrfDistrictLabel, profile['district']),
                    _detailRow(context.l10n.hrfWardLabel, profile['ward']),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.hrfEmploymentTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow(context.l10n.hrfDepartmentLabel, employee['departmentName'] ?? employee['department']),
                    _detailRow(context.l10n.hrfDesignationLabel, profile['designation']),
                    _detailRow(context.l10n.hrfStaffRoleLabel, employee['roleId']),
                    _detailRow(context.l10n.hrfEmploymentTypeLabel, employee['employmentType']),
                    _detailRow(context.l10n.hrfHireDateLabel, employee['hireDate']),
                    _detailRow(context.l10n.hrfStatusLabel, employee['status']),
                    _detailRow(context.l10n.hrfBasicSalaryLabel, employee['basicSalary']),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.hrfContactTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow(context.l10n.hrfPhoneLabel, employee['phone']),
                    _detailRow(context.l10n.email, employee['email']),
                    _detailRow(context.l10n.hrfEmergencyContactLabel, employee['emergencyContact']),
                    _detailRow(context.l10n.hrfEmergencyNameLabel, profile['emergencyContactName']),
                    _detailRow(context.l10n.hrfEmergencyPhoneLabel, profile['emergencyContactPhone']),
                    _detailRow(context.l10n.hrfRelationshipLabel, profile['emergencyContactRelationship']),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: context.l10n.hrfStatutoryPayrollTitle,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _detailRow(context.l10n.hrfTinLabel, employee['tinNumber']),
                    _detailRow(context.l10n.hrfNssfLabel, employee['nssfNumber']),
                    _detailRow(context.l10n.hrfPensionLabel, employee['pensionNumber']),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              HrEmployeeDocumentsSection(
                employeeId: employeeId,
                documents: documents,
                canEdit: false,
                onChanged: () => ref.invalidate(hrEmployeeProvider(employeeId)),
              ),
              if (isTeaching) ...[
                const SizedBox(height: AppSpacing.lg),
                ErpSectionCard(
                  title: context.l10n.hrfAcademicTitle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _detailRow(context.l10n.hrfSchoolLevelLabel, TeachingSchoolLevel.labelFor(academic['teachingLevel']?.toString())),
                      _detailRow(context.l10n.hrfTeachingExperienceYearsLabel, academic['teachingExperienceYears']),
                      _detailRow(context.l10n.hrfQualifiedSubjectsCountLabel, academic['qualifiedSubjectCount']),
                      _detailRow(context.l10n.hrfSubjectNamesLabel, academic['subjectsAssigned']),
                      _detailRow(context.l10n.hrfClassesAssignedLabel, academic['classesAssigned']),
                      _detailRow(context.l10n.hrfProfessionalRegistrationLabel, academic['professionalRegistrationNumber']),
                      _detailRow(context.l10n.hrfTeachingLicenseLabel, academic['teachingLicenseNumber']),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                HrTeacherQualificationSection(
                  employeeId: employeeId,
                  defaultSubjectLevel: academic['teachingLevel']?.toString(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, Object? value) {
    final text = value?.toString();
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 160, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class HrEmployeeFormPage extends ConsumerStatefulWidget {
  const HrEmployeeFormPage({super.key, this.employeeId});
  final String? employeeId;

  bool get isEdit => employeeId != null && employeeId!.isNotEmpty;

  @override
  ConsumerState<HrEmployeeFormPage> createState() => _HrEmployeeFormPageState();
}

class _HrEmployeeFormPageState extends ConsumerState<HrEmployeeFormPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TabController _tabs;
  bool _loading = true;
  bool _saving = false;
  /// Set after first save during new-employee enrollment so qualifications can be added.
  String? _savedEmployeeId;

  String? get _effectiveEmployeeId =>
      widget.isEdit ? widget.employeeId : _savedEmployeeId;

  final _employeeNumber = TextEditingController();
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  String _gender = 'MALE';
  final _dob = TextEditingController();
  final _nationalityOther = TextEditingController();
  var _nationalityOption = defaultNationality;
  String _maritalStatus = 'SINGLE';
  final _nationalId = TextEditingController();
  final _voterId = TextEditingController();
  final _drivingLicense = TextEditingController();
  final _tin = TextEditingController();

  final _phone = TextEditingController();
  final _altPhone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _region = TextEditingController();
  final _district = TextEditingController();
  final _ward = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _emergencyRelation = TextEditingController();

  String _staffType = 'TEACHING';
  String? _departmentId;
  String? _designationRoleId;
  String _employmentType = 'PERMANENT';
  String _status = 'ACTIVE';
  final _hireDate = TextEditingController();
  final _probationStart = TextEditingController();
  final _probationEnd = TextEditingController();
  final _basicSalary = TextEditingController();

  final _username = TextEditingController();
  String? _systemRole;
  String _accountStatus = 'PENDING';

  final _bankName = TextEditingController();
  final _accountName = TextEditingController();
  final _accountNumber = TextEditingController();
  final _branch = TextEditingController();
  final _mobileMoney = TextEditingController();
  final _nssf = TextEditingController();
  final _pension = TextEditingController();
  final _paye = TextEditingController();

  final _annualLeave = TextEditingController(text: '28');
  final _sickLeave = TextEditingController(text: '14');
  final _maternityLeave = TextEditingController(text: '84');
  final _compassionLeave = TextEditingController(text: '5');

  final _profReg = TextEditingController();
  final _teachingLicense = TextEditingController();
  final _subjects = TextEditingController();
  final _subjectCount = TextEditingController();
  final _classes = TextEditingController();
  final _experienceYears = TextEditingController();
  String _teachingLevel = TeachingSchoolLevel.secondary.code;

  final _bloodGroup = TextEditingController();
  final _allergies = TextEditingController();
  final _chronic = TextEditingController();
  final _medicalNotes = TextEditingController();

  final _checkInMethod = TextEditingController(text: 'MANUAL');
  final _rfid = TextEditingController();
  final _fingerprintId = TextEditingController();

  List<Map<String, dynamic>> _departments = [];
  PickedHrFile? _passportPhoto;
  PickedHrFile? _employmentContract;
  final List<PendingHrCertificate> _pendingCertificates = [];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 7, vsync: this);
    _hireDate.text = DateTime.now().toIso8601String().substring(0, 10);
    _load();
  }

  String? _departmentIdForCode(String code) {
    for (final d in _departments) {
      if (d['code'] == code) return d['id'] as String?;
    }
    return _departments.isEmpty ? null : _departments.first['id'] as String?;
  }

  String? _defaultDepartmentForStaffType(String staffType) {
    return staffType == 'TEACHING' ? _departmentIdForCode('ACAD') : _departmentIdForCode('ADMIN');
  }

  String _defaultDesignationForStaffType(String staffType) {
    return staffType == 'TEACHING' ? 'subjectTeacher' : 'hrStaff';
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(hrRepositoryProvider);
      _departments = await repo.listDepartments();
      if (_departments.isNotEmpty) _departmentId ??= _defaultDepartmentForStaffType(_staffType);
      if (widget.isEdit) {
        final e = await repo.getEmployee(widget.employeeId!);
        _populate(e);
      } else {
        _employeeNumber.text = await repo.nextEmployeeNumber();
        _designationRoleId ??= _defaultDesignationForStaffType(_staffType);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _populate(Map<String, dynamic> e) {
    final p = Map<String, dynamic>.from(e['profile'] as Map? ?? {});
    _employeeNumber.text = e['employeeNumber'] as String? ?? '';
    _firstName.text = e['firstName'] as String? ?? '';
    _middleName.text = e['middleName'] as String? ?? '';
    _lastName.text = e['lastName'] as String? ?? '';
    _gender = e['gender'] as String? ?? 'MALE';
    _dob.text = e['dateOfBirth'] as String? ?? '';
    final parsedNationality = parseStoredNationality(p['nationality'] as String?);
    _nationalityOption = parsedNationality.option;
    _nationalityOther.text = parsedNationality.other;
    _maritalStatus = p['maritalStatus'] as String? ?? 'SINGLE';
    _nationalId.text = TanzanianNida.format(e['nationalId'] as String? ?? '') ??
        (e['nationalId'] as String? ?? '');
    _voterId.text = p['voterIdNumber'] as String? ?? '';
    _drivingLicense.text = TanzanianDrivingLicense.normalize(
      p['drivingLicenseNumber'] as String? ?? '',
    );
    _tin.text = e['tinNumber'] as String? ?? '';
    _phone.text = e['phone'] as String? ?? '';
    _altPhone.text = p['altPhone'] as String? ?? '';
    _email.text = e['email'] as String? ?? '';
    _address.text = e['address'] as String? ?? '';
    _region.text = p['region'] as String? ?? '';
    _district.text = p['district'] as String? ?? '';
    _ward.text = p['ward'] as String? ?? '';
    _emergencyName.text = p['emergencyContactName'] as String? ?? '';
    _emergencyPhone.text = p['emergencyContactPhone'] as String? ?? '';
    _emergencyRelation.text = p['emergencyContactRelationship'] as String? ?? '';
    _staffType = p['staffType'] as String? ?? 'TEACHING';
    _departmentId = e['departmentId'] as String?;
    final roleId = e['roleId'] as String?;
    final designationLabel = p['designation'] as String?;
    _designationRoleId = hrDesignationForRoleId(roleId)?.roleId ??
        hrDesignationForLabel(designationLabel)?.roleId;
    _employmentType = e['employmentType'] as String? ?? 'PERMANENT';
    _status = e['status'] as String? ?? 'ACTIVE';
    _hireDate.text = e['hireDate'] as String? ?? '';
    _probationStart.text = p['probationStartDate'] as String? ?? '';
    _probationEnd.text = p['probationEndDate'] as String? ?? '';
    _basicSalary.text = '${e['basicSalary'] ?? ''}';
    _username.text = p['username'] as String? ?? '';
    _systemRole = p['systemRole'] as String?;
    _accountStatus = p['accountStatus'] as String? ?? 'PENDING';
    final payroll = Map<String, dynamic>.from(p['payrollInfo'] as Map? ?? {});
    _bankName.text = payroll['bankName'] as String? ?? '';
    _accountName.text = payroll['accountName'] as String? ?? '';
    _accountNumber.text = payroll['accountNumber'] as String? ?? '';
    _branch.text = payroll['branch'] as String? ?? '';
    _mobileMoney.text = payroll['mobileMoneyNumber'] as String? ?? '';
    _nssf.text = e['nssfNumber'] as String? ?? '';
    _pension.text = e['pensionNumber'] as String? ?? '';
    _paye.text = payroll['payeNumber'] as String? ?? '';
    final leave = leaveDaysFromProfile(p['leaveBalances'] ?? e['leaveBalances']);
    _annualLeave.text = '${leave['annual'] ?? 28}';
    _sickLeave.text = '${leave['sick'] ?? 14}';
    _maternityLeave.text = '${leave['maternity'] ?? 84}';
    _compassionLeave.text = '${leave['compassion'] ?? 5}';
    final academic = Map<String, dynamic>.from(p['academicInfo'] as Map? ?? {});
    _profReg.text = academic['professionalRegistrationNumber'] as String? ?? '';
    _teachingLicense.text = academic['teachingLicenseNumber'] as String? ?? '';
    _subjects.text = academic['subjectsAssigned'] as String? ?? '';
    _subjectCount.text = '${academic['qualifiedSubjectCount'] ?? ''}';
    _classes.text = academic['classesAssigned'] as String? ?? '';
    _experienceYears.text = '${academic['teachingExperienceYears'] ?? ''}';
    _teachingLevel = TeachingSchoolLevel.fromCode(academic['teachingLevel'] as String?).code;
    final medical = Map<String, dynamic>.from(p['medicalInfo'] as Map? ?? {});
    _bloodGroup.text = medical['bloodGroup'] as String? ?? '';
    _allergies.text = medical['allergies'] as String? ?? '';
    _chronic.text = medical['chronicConditions'] as String? ?? '';
    _medicalNotes.text = medical['medicalNotes'] as String? ?? '';
    final attendance = Map<String, dynamic>.from(p['attendanceInfo'] as Map? ?? {});
    _checkInMethod.text = attendance['checkInMethod'] as String? ?? 'MANUAL';
    _rfid.text = attendance['rfidCardNumber'] as String? ?? '';
    _fingerprintId.text = attendance['fingerprintId'] as String? ?? '';
  }

  Map<String, dynamic> _payload() {
    final roleId = _designationRoleId ?? _defaultDesignationForStaffType(_staffType);
    final designation = hrDesignationLabel(roleId);
    return {
      if (widget.isEdit) 'id': widget.employeeId,
      'employeeNumber': _employeeNumber.text.trim(),
      'firstName': _firstName.text.trim(),
      'middleName': _middleName.text.trim().isEmpty ? null : _middleName.text.trim(),
      'lastName': _lastName.text.trim(),
      'gender': _gender,
      'dateOfBirth': _dob.text.trim(),
      'phone': _phone.text.trim(),
      'email': _email.text.trim(),
      'address': _address.text.trim(),
      'nationalId': TanzanianNida.normalizeOrNull(_nationalId.text) ?? '',
      'tinNumber': _tin.text.trim().isEmpty ? null : _tin.text.trim(),
      'nssfNumber': _nssf.text.trim().isEmpty ? null : _nssf.text.trim(),
      'pensionNumber': _pension.text.trim().isEmpty ? null : _pension.text.trim(),
      'departmentId': _departmentId,
      'roleId': _systemRole ?? roleId,
      'employmentType': _employmentType,
      'hireDate': _hireDate.text.trim(),
      'status': _status,
      'basicSalary': double.tryParse(_basicSalary.text.trim()),
      'profile': {
        'nationality': resolveNationality(_nationalityOption, _nationalityOther.text),
        'maritalStatus': _maritalStatus,
        'voterIdNumber': _voterId.text.trim(),
        'drivingLicenseNumber':
            TanzanianDrivingLicense.normalizeOrNull(_drivingLicense.text) ?? '',
        'altPhone': _altPhone.text.trim(),
        'region': _region.text.trim(),
        'district': _district.text.trim(),
        'ward': _ward.text.trim(),
        'emergencyContactName': _emergencyName.text.trim(),
        'emergencyContactPhone': _emergencyPhone.text.trim(),
        'emergencyContactRelationship': _emergencyRelation.text.trim(),
        'staffType': _staffType,
        'designation': designation,
        'probationStartDate': _probationStart.text.trim(),
        'probationEndDate': _probationEnd.text.trim(),
        'username': _username.text.trim(),
        'systemRole': _systemRole ?? roleId,
        'accountStatus': _accountStatus,
        'payrollInfo': {
          'bankName': _bankName.text.trim(),
          'accountName': _accountName.text.trim(),
          'accountNumber': _accountNumber.text.trim(),
          'branch': _branch.text.trim(),
          'mobileMoneyNumber': _mobileMoney.text.trim(),
          'payeNumber': _paye.text.trim(),
        },
        'leaveBalances': leaveBalanceStorageFromDays(
          annual: int.tryParse(_annualLeave.text) ?? 28,
          sick: int.tryParse(_sickLeave.text) ?? 14,
          maternity: int.tryParse(_maternityLeave.text) ?? 84,
          compassion: int.tryParse(_compassionLeave.text) ?? 5,
        ),
        if (_staffType == 'TEACHING')
          'academicInfo': {
            'professionalRegistrationNumber': _profReg.text.trim(),
            'teachingLicenseNumber': _teachingLicense.text.trim(),
            'teachingLevel': _teachingLevel,
            'qualifiedSubjectCount': int.tryParse(_subjectCount.text.trim()),
            'subjectsAssigned': _subjects.text.trim(),
            'classesAssigned': _classes.text.trim(),
            'teachingExperienceYears': int.tryParse(_experienceYears.text),
          },
        'medicalInfo': {
          'bloodGroup': _bloodGroup.text.trim(),
          'allergies': _allergies.text.trim(),
          'chronicConditions': _chronic.text.trim(),
          'medicalNotes': _medicalNotes.text.trim(),
        },
        'attendanceInfo': {
          'checkInMethod': _checkInMethod.text.trim(),
          'rfidCardNumber': _rfid.text.trim(),
          'fingerprintId': _fingerprintId.text.trim(),
        },
      },
    };
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      if (_firstName.text.trim().isEmpty || _lastName.text.trim().isEmpty) {
        _tabs.animateTo(0);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.requiredField)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final repo = ref.read(hrRepositoryProvider);
      final payload = _payload();
      final existingId = _effectiveEmployeeId;
      if (existingId != null && existingId.isNotEmpty) {
        await repo.updateEmployee(existingId, payload);
      } else {
        final created = await repo.createEmployee(payload);
        final newId = created['id']?.toString();
        if (newId != null && newId.isNotEmpty) {
          _savedEmployeeId = newId;
          if (_passportPhoto != null || _employmentContract != null || _pendingCertificates.isNotEmpty) {
            await uploadHrEnrollmentDocuments(
              repo: repo,
              employeeId: newId,
              passportPhoto: _passportPhoto,
              employmentContract: _employmentContract,
              certificates: _pendingCertificates,
            );
          }
        }
      }
      ref.invalidate(hrEmployeesProvider);
      if (existingId != null) {
        ref.invalidate(hrEmployeeProvider(existingId));
      }
      if (_savedEmployeeId != null) {
        ref.invalidate(hrEmployeeProvider(_savedEmployeeId!));
      }
      if (!mounted) return;
      final id = _effectiveEmployeeId;
      final teaching = _staffType == 'TEACHING';
      final justCreated = existingId == null && _savedEmployeeId != null;
      if (justCreated && teaching && id != null) {
        setState(() {});
        _tabs.animateTo(5);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.hrfEmployeeCreatedAddQualifications)),
        );
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(existingId != null ? context.l10n.hrfEmployeeUpdated : context.l10n.hrfEmployeeCreated)),
      );
      if (id != null && id.isNotEmpty) {
        context.go('/hr/employees/$id/enrollment-confirmation');
      } else {
        context.go('/hr/employees');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiErrorMessage(e))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final c in [
      _employeeNumber, _firstName, _middleName, _lastName, _dob, _nationalityOther, _nationalId,
      _voterId, _drivingLicense, _tin, _phone, _altPhone, _email, _address, _region, _district,
      _ward, _emergencyName, _emergencyPhone, _emergencyRelation, _hireDate, _probationStart,
      _probationEnd, _basicSalary, _username, _bankName, _accountName, _accountNumber, _branch,
      _mobileMoney, _nssf, _pension, _paye, _annualLeave, _sickLeave, _maternityLeave,
      _compassionLeave, _profReg, _teachingLicense, _subjects, _subjectCount, _classes, _experienceYears,
      _bloodGroup, _allergies, _chronic, _medicalNotes, _checkInMethod, _rfid, _fingerprintId,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return ErpPageScaffold(title: context.l10n.hrEmployee, showBack: true, scrollBody: false, child: const Center(child: CircularProgressIndicator()));
    }
    return ErpPageScaffold(
      title: widget.isEdit
          ? context.l10n.hrfEditEmployeeTitle
          : _savedEmployeeId == null
              ? context.l10n.hrfAddEmployeeTitle
              : context.l10n.hrfAddEmployeeQualificationsTitle,
      subtitle: _staffType == 'TEACHING' && _savedEmployeeId == null
          ? context.l10n.hrfTeachingSubtitle
          : context.l10n.hrfDefaultSubtitle,
      showBack: true,
      scrollBody: false,
      actions: [
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(_effectiveEmployeeId != null ? context.l10n.save : context.l10n.createLabel),
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TabBar(
              controller: _tabs,
              isScrollable: true,
              tabs: [
                Tab(text: context.l10n.hrfTabBasic),
                Tab(text: context.l10n.hrfTabContact),
                Tab(text: context.l10n.hrfTabEmployment),
                Tab(text: context.l10n.hrfTabSystem),
                Tab(text: context.l10n.hrfTabPayroll),
                Tab(text: context.l10n.hrfTabAcademic),
                Tab(text: context.l10n.hrfTabOther),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _basicTab(),
                  _contactTab(),
                  _employmentTab(),
                  _systemTab(),
                  _payrollTab(),
                  _academicTab(),
                  _otherTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _basicTab() => _scroll([
    TextFormField(
      controller: _employeeNumber,
      readOnly: true,
      decoration: InputDecoration(labelText: context.l10n.hrfEmployeeNumberAuto),
    ),
    TextFormField(controller: _firstName, decoration: InputDecoration(labelText: context.l10n.hrfFirstNameRequired), validator: _req),
    TextFormField(controller: _middleName, decoration: InputDecoration(labelText: context.l10n.hrfMiddleName)),
    TextFormField(controller: _lastName, decoration: InputDecoration(labelText: context.l10n.hrfLastNameRequired), validator: _req),
    DropdownButtonFormField<String>(
      initialValue: _gender,
      decoration: InputDecoration(labelText: context.l10n.hrfGenderLabel),
      items: const ['MALE', 'FEMALE', 'OTHER'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
      onChanged: (v) => setState(() => _gender = v!),
    ),
    ErpDateField(controller: _dob, label: context.l10n.hrfDateOfBirthLabel, lastDate: DateTime.now()),
    ErpNationalityField(
      selected: _nationalityOption,
      otherController: _nationalityOther,
      label: context.l10n.hrfNationalityLabel,
      onSelectedChanged: (v) => setState(() => _nationalityOption = v ?? defaultNationality),
    ),
    DropdownButtonFormField<String>(
      initialValue: _maritalStatus,
      decoration: InputDecoration(labelText: context.l10n.hrfMaritalStatusLabel),
      items: const ['SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED']
          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
          .toList(),
      onChanged: (v) => setState(() => _maritalStatus = v!),
    ),
    ErpNidaField(controller: _nationalId, label: context.l10n.hrfNationalIdLabel),
    TextFormField(controller: _voterId, decoration: InputDecoration(labelText: context.l10n.hrfVoterIdLabel)),
    ErpDrivingLicenseField(
      controller: _drivingLicense,
      label: context.l10n.hrfDrivingLicenseLabel,
    ),
    TextFormField(controller: _tin, decoration: InputDecoration(labelText: context.l10n.hrfTinNumberLabel)),
    const SizedBox(height: AppSpacing.lg),
    if (_effectiveEmployeeId != null)
      HrEmployeeDocumentsSection(
        employeeId: _effectiveEmployeeId!,
        section: HrDocumentsSection.passport,
        onChanged: () => ref.invalidate(hrEmployeeProvider(_effectiveEmployeeId!)),
      )
    else
      HrEnrollmentPassportPanel(
        passportPhoto: _passportPhoto,
        onPassportChanged: (file) => setState(() => _passportPhoto = file),
        onChanged: () => setState(() {}),
      ),
  ]);

  Widget _contactTab() => _scroll([
    ErpPhoneField(controller: _phone, label: context.l10n.hrfMobileNumberLabel),
    ErpPhoneField(controller: _altPhone, label: context.l10n.hrfAlternativePhoneLabel),
    TextFormField(controller: _email, decoration: InputDecoration(labelText: context.l10n.email)),
    TextFormField(controller: _address, decoration: InputDecoration(labelText: context.l10n.hrfPhysicalAddressLabel), maxLines: 2),
    TextFormField(controller: _region, decoration: InputDecoration(labelText: context.l10n.hrfRegionLabel)),
    TextFormField(controller: _district, decoration: InputDecoration(labelText: context.l10n.hrfDistrictLabel)),
    TextFormField(controller: _ward, decoration: InputDecoration(labelText: context.l10n.hrfWardLabel)),
    TextFormField(controller: _emergencyName, decoration: InputDecoration(labelText: context.l10n.hrfEmergencyContactNameLabel)),
    ErpPhoneField(controller: _emergencyPhone, label: context.l10n.hrfEmergencyContactPhoneLabel),
    TextFormField(controller: _emergencyRelation, decoration: InputDecoration(labelText: context.l10n.hrfEmergencyRelationshipLabel)),
  ]);

  Widget _employmentTab() => _scroll([
    DropdownButtonFormField<String>(
      initialValue: _staffType,
      decoration: InputDecoration(labelText: context.l10n.hrfStaffTypeLabel),
      items: const ['TEACHING', 'NON_TEACHING'].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
      onChanged: (v) => setState(() {
        _staffType = v!;
        _departmentId = _defaultDepartmentForStaffType(v);
        _designationRoleId = _defaultDesignationForStaffType(v);
      }),
    ),
    DropdownButtonFormField<String>(
      initialValue: _departmentId,
      decoration: InputDecoration(labelText: context.l10n.hrfDepartmentLabel),
      items: _departments
          .map((d) => DropdownMenuItem(value: d['id'] as String, child: Text(d['name'] as String? ?? '')))
          .toList(),
      onChanged: (v) => setState(() => _departmentId = v),
    ),
    DropdownButtonFormField<String>(
      initialValue: _designationRoleId,
      decoration: InputDecoration(labelText: context.l10n.hrfDesignationPositionLabel),
      items: hrDesignations
          .map((d) => DropdownMenuItem(value: d.roleId, child: Text(d.label)))
          .toList(),
      onChanged: (v) => setState(() => _designationRoleId = v),
    ),
    DropdownButtonFormField<String>(
      initialValue: _employmentType,
      decoration: InputDecoration(labelText: context.l10n.hrfEmploymentTypeLabel),
      items: const ['PERMANENT', 'CONTRACT', 'TEMPORARY', 'PART_TIME']
          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
          .toList(),
      onChanged: (v) => setState(() => _employmentType = v!),
    ),
    DropdownButtonFormField<String>(
      initialValue: _status,
      decoration: InputDecoration(labelText: context.l10n.hrfEmploymentStatusLabel),
      items: const ['ACTIVE', 'SUSPENDED', 'ON_LEAVE', 'RESIGNED', 'RETIRED', 'TERMINATED']
          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
          .toList(),
      onChanged: (v) => setState(() => _status = v!),
    ),
    ErpDateField(controller: _hireDate, label: context.l10n.hrfDateHiredLabel, lastDate: DateTime(DateTime.now().year + 2)),
    ErpDateField(controller: _probationStart, label: context.l10n.hrfProbationStartLabel, lastDate: DateTime(DateTime.now().year + 2)),
    ErpDateField(controller: _probationEnd, label: context.l10n.hrfProbationEndLabel, lastDate: DateTime(DateTime.now().year + 2)),
    TextFormField(controller: _basicSalary, decoration: InputDecoration(labelText: context.l10n.hrfBasicSalaryInputLabel), keyboardType: TextInputType.number),
    const SizedBox(height: AppSpacing.lg),
    if (_effectiveEmployeeId != null)
      HrEmployeeDocumentsSection(
        employeeId: _effectiveEmployeeId!,
        section: HrDocumentsSection.contract,
        onChanged: () => ref.invalidate(hrEmployeeProvider(_effectiveEmployeeId!)),
      )
    else
      HrEnrollmentContractPanel(
        contract: _employmentContract,
        onContractChanged: (file) => setState(() => _employmentContract = file),
        onChanged: () => setState(() {}),
      ),
  ]);

  Widget _systemTab() => _scroll([
    Text(context.l10n.hrfLinkAccountHint, style: Theme.of(context).textTheme.bodySmall),
    TextFormField(controller: _username, decoration: InputDecoration(labelText: context.l10n.hrfUsernameEmailLoginLabel)),
    DropdownButtonFormField<String>(
      initialValue: _systemRole ?? _designationRoleId,
      decoration: InputDecoration(labelText: context.l10n.hrfSystemRoleLabel),
      items: hrDesignations
          .map((d) => DropdownMenuItem(value: d.roleId, child: Text(d.label)))
          .toList(),
      onChanged: (v) => setState(() => _systemRole = v),
    ),
    DropdownButtonFormField<String>(
      initialValue: _accountStatus,
      decoration: InputDecoration(
        labelText: context.l10n.hrfAccountStatusLabel,
        helperText: widget.isEdit ? null : 'New employees stay PENDING until School Administrator creates their login.',
      ),
      items: const ['PENDING', 'ACTIVE', 'SUSPENDED', 'DISABLED']
          .map((g) => DropdownMenuItem(value: g, child: Text(g)))
          .toList(),
      onChanged: widget.isEdit ? (v) => setState(() => _accountStatus = v!) : null,
    ),
  ]);

  Widget _payrollTab() => _scroll([
    TextFormField(controller: _bankName, decoration: InputDecoration(labelText: context.l10n.hrfBankNameLabel)),
    TextFormField(controller: _accountName, decoration: InputDecoration(labelText: context.l10n.hrfAccountNameLabel)),
    TextFormField(controller: _accountNumber, decoration: InputDecoration(labelText: context.l10n.hrfAccountNumberLabel)),
    TextFormField(controller: _branch, decoration: InputDecoration(labelText: context.l10n.hrfBranchLabel)),
    ErpPhoneField(controller: _mobileMoney, label: context.l10n.hrfMobileMoneyNumberLabel),
    TextFormField(controller: _nssf, decoration: InputDecoration(labelText: context.l10n.hrfNssfNumberLabel)),
    TextFormField(controller: _pension, decoration: InputDecoration(labelText: context.l10n.hrfPensionNumberLabel)),
    TextFormField(controller: _paye, decoration: InputDecoration(labelText: context.l10n.hrfPayeNumberLabel)),
    const SizedBox(height: AppSpacing.md),
    Text(context.l10n.hrfLeaveEntitlementsDays, style: Theme.of(context).textTheme.titleSmall),
    TextFormField(controller: _annualLeave, decoration: InputDecoration(labelText: context.l10n.hrfAnnualLeaveLabel), keyboardType: TextInputType.number),
    TextFormField(controller: _sickLeave, decoration: InputDecoration(labelText: context.l10n.hrfSickLeaveLabel), keyboardType: TextInputType.number),
    TextFormField(controller: _maternityLeave, decoration: InputDecoration(labelText: context.l10n.hrfMaternityLeaveLabel), keyboardType: TextInputType.number),
    TextFormField(controller: _compassionLeave, decoration: InputDecoration(labelText: context.l10n.hrfCompassionLeaveLabel), keyboardType: TextInputType.number),
  ]);

  Widget _academicTab() => _scroll([
    if (_effectiveEmployeeId != null)
      HrEmployeeDocumentsSection(
        employeeId: _effectiveEmployeeId!,
        section: HrDocumentsSection.certificates,
        onChanged: () => ref.invalidate(hrEmployeeProvider(_effectiveEmployeeId!)),
      )
    else
      HrEnrollmentCertificatesPanel(
        certificates: _pendingCertificates,
        onChanged: () => setState(() {}),
      ),
    const SizedBox(height: AppSpacing.lg),
    if (_staffType != 'TEACHING')
      Text(context.l10n.hrfAcademicFieldsTeachingOnly)
    else ...[
      DropdownButtonFormField<String>(
        initialValue: _teachingLevel,
        decoration: InputDecoration(
          labelText: context.l10n.hrfSchoolLevelTaughtRequired,
          helperText: context.l10n.hrfSchoolLevelTaughtHelper,
        ),
        items: teachingSchoolLevelCodes
            .map((l) => DropdownMenuItem(value: l.code, child: Text(l.label)))
            .toList(),
        onChanged: (v) => setState(() => _teachingLevel = v ?? _teachingLevel),
      ),
      TextFormField(
        controller: _experienceYears,
        decoration: InputDecoration(labelText: context.l10n.hrfTeachingExperienceInputLabel),
        keyboardType: TextInputType.number,
      ),
      TextFormField(
        controller: _subjectCount,
        decoration: InputDecoration(
          labelText: context.l10n.hrfNumberQualifiedSubjectsLabel,
          helperText: context.l10n.hrfNumberQualifiedSubjectsHelper,
        ),
        keyboardType: TextInputType.number,
      ),
      TextFormField(
        controller: _subjects,
        decoration: InputDecoration(
          labelText: context.l10n.hrfSubjectNamesInputLabel,
          helperText: context.l10n.hrfSubjectNamesInputHelper,
        ),
      ),
      TextFormField(controller: _profReg, decoration: InputDecoration(labelText: context.l10n.hrfProfessionalRegistrationInputLabel)),
      TextFormField(controller: _teachingLicense, decoration: InputDecoration(labelText: context.l10n.hrfTeachingLicenseInputLabel)),
      TextFormField(controller: _classes, decoration: InputDecoration(labelText: context.l10n.hrfClassesStreamsAssignedLabel)),
      const SizedBox(height: AppSpacing.lg),
      if (_effectiveEmployeeId != null)
        HrTeacherQualificationSection(
          employeeId: _effectiveEmployeeId!,
          defaultSubjectLevel: _teachingLevel,
        )
      else
        ErpSectionCard(
          title: context.l10n.hrfTeacherQualificationsTitle,
          subtitle: context.l10n.hrfTeacherQualificationsSubtitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.hrfSaveRecordFirstHint,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              FilledButton.tonalIcon(
                onPressed: _saving ? null : _save,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: Text(context.l10n.hrfCreateEmployeeToUnlock),
              ),
            ],
          ),
        ),
    ],
  ]);

  Widget _otherTab() => _scroll([
    Text(context.l10n.hrfMedicalTitle, style: Theme.of(context).textTheme.titleSmall),
    TextFormField(controller: _bloodGroup, decoration: InputDecoration(labelText: context.l10n.hrfBloodGroupLabel)),
    TextFormField(controller: _allergies, decoration: InputDecoration(labelText: context.l10n.hrfAllergiesLabel)),
    TextFormField(controller: _chronic, decoration: InputDecoration(labelText: context.l10n.hrfChronicConditionsLabel)),
    TextFormField(controller: _medicalNotes, decoration: InputDecoration(labelText: context.l10n.hrfMedicalNotesLabel), maxLines: 2),
    const SizedBox(height: AppSpacing.md),
    Text(context.l10n.hrfAttendanceDevicesTitle, style: Theme.of(context).textTheme.titleSmall),
    TextFormField(controller: _checkInMethod, decoration: InputDecoration(labelText: context.l10n.hrfCheckInMethodLabel)),
    TextFormField(controller: _rfid, decoration: InputDecoration(labelText: context.l10n.hrfRfidCardNumberLabel)),
    TextFormField(controller: _fingerprintId, decoration: InputDecoration(labelText: context.l10n.hrfFingerprintIdLabel)),
  ]);

  Widget _scroll(List<Widget> children) => _KeepAliveTab(
        child: ListView(
          padding: AppSpacing.page,
          children: children
              .expand((w) => [w, const SizedBox(height: AppSpacing.md)])
              .toList(),
        ),
      );

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? context.l10n.requiredField : null;
}

class _KeepAliveTab extends StatefulWidget {
  const _KeepAliveTab({required this.child});
  final Widget child;

  @override
  State<_KeepAliveTab> createState() => _KeepAliveTabState();
}

class _KeepAliveTabState extends State<_KeepAliveTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
