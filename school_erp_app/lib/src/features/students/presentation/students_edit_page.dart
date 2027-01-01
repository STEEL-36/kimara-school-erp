import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_documents_section.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_streams_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/student_assignment_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/nationalities.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_nida.dart';
import 'package:school_erp_app/src/shared/widgets/erp_date_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_nida_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_nationality_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_phone_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StudentEditPage extends ConsumerStatefulWidget {
  const StudentEditPage({super.key, required this.studentId});
  final String studentId;

  @override
  ConsumerState<StudentEditPage> createState() => _StudentEditPageState();
}

class _StudentEditPageState extends ConsumerState<StudentEditPage> {
  final _formKey = GlobalKey<FormState>();

  final _admissionNo = TextEditingController();
  final _bankControlNumber = TextEditingController();
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _dateOfBirth = TextEditingController();
  final _nidaNumber = TextEditingController();
  final _nationalityOther = TextEditingController();
  final _previousSchool = TextEditingController();
  final _previousSchoolHeadmasterPhone = TextEditingController();
  final _fatherFirstName = TextEditingController();
  final _fatherLastName = TextEditingController();
  final _fatherNida = TextEditingController();
  final _fatherPhone = TextEditingController();
  final _fatherEmail = TextEditingController();
  final _motherFirstName = TextEditingController();
  final _motherLastName = TextEditingController();
  final _motherNida = TextEditingController();
  final _motherPhone = TextEditingController();
  final _motherEmail = TextEditingController();
  final _guardianFirstName = TextEditingController();
  final _guardianLastName = TextEditingController();
  final _guardianNida = TextEditingController();
  final _guardianPhone = TextEditingController();
  final _guardianEmail = TextEditingController();
  final _guardianRelation = TextEditingController();
  final _healthNotes = TextEditingController();
  final _pickupPoint = TextEditingController();
  final _academicYear = TextEditingController();

  var _gender = AdmissionOptions.genders.first;
  var _studentType = AdmissionOptions.studentTypes.first;
  var _religion = AdmissionOptions.religions.first;
  var _nationalityOption = defaultNationality;
  var _studentStatus = AdmissionOptions.studentStatuses.first;
  var _primaryContact = AdmissionOptions.primaryContacts.first;
  var _fatherLivingStatus = AdmissionOptions.parentLivingStatuses.first;
  var _motherLivingStatus = AdmissionOptions.parentLivingStatuses.first;
  String? _className;
  String? _streamName;
  String? _route;
  var _transportRequired = false;
  var _submitting = false;
  var _initialized = false;
  String? _submitError;
  String? _admissionDate;

  @override
  void dispose() {
    _admissionNo.dispose();
    _bankControlNumber.dispose();
    _firstName.dispose();
    _middleName.dispose();
    _lastName.dispose();
    _dateOfBirth.dispose();
    _nidaNumber.dispose();
    _nationalityOther.dispose();
    _previousSchool.dispose();
    _previousSchoolHeadmasterPhone.dispose();
    _fatherFirstName.dispose();
    _fatherLastName.dispose();
    _fatherNida.dispose();
    _fatherPhone.dispose();
    _fatherEmail.dispose();
    _motherFirstName.dispose();
    _motherLastName.dispose();
    _motherNida.dispose();
    _motherPhone.dispose();
    _motherEmail.dispose();
    _guardianFirstName.dispose();
    _guardianLastName.dispose();
    _guardianNida.dispose();
    _guardianPhone.dispose();
    _guardianEmail.dispose();
    _guardianRelation.dispose();
    _healthNotes.dispose();
    _pickupPoint.dispose();
    _academicYear.dispose();
    super.dispose();
  }

  void _populateFrom(StudentRegistration reg) {
    if (_initialized) return;
    _initialized = true;

    _admissionNo.text = reg.admissionNo;
    _bankControlNumber.text = reg.bankControlNumber ?? '';
    _firstName.text = reg.firstName;
    _middleName.text = reg.middleName ?? '';
    _lastName.text = reg.lastName;
    _dateOfBirth.text = reg.dateOfBirth ?? '';
    _nidaNumber.text = TanzanianNida.format(reg.nidaNumber ?? '') ?? (reg.nidaNumber ?? '');
    _previousSchool.text = reg.previousSchool ?? '';
    _previousSchoolHeadmasterPhone.text = reg.previousSchoolHeadmasterPhone ?? '';
    _academicYear.text = reg.academicYear;
    _fatherFirstName.text = reg.fatherFirstName ?? '';
    _fatherLastName.text = reg.fatherLastName ?? '';
    _fatherNida.text = TanzanianNida.format(reg.fatherNida ?? '') ?? (reg.fatherNida ?? '');
    _fatherPhone.text = reg.fatherPhone ?? '';
    _fatherEmail.text = reg.fatherEmail ?? '';
    _motherFirstName.text = reg.motherFirstName ?? '';
    _motherLastName.text = reg.motherLastName ?? '';
    _motherNida.text = TanzanianNida.format(reg.motherNida ?? '') ?? (reg.motherNida ?? '');
    _motherPhone.text = reg.motherPhone ?? '';
    _motherEmail.text = reg.motherEmail ?? '';
    _guardianFirstName.text = reg.guardianFirstName ?? '';
    _guardianLastName.text = reg.guardianLastName ?? '';
    _guardianNida.text = TanzanianNida.format(reg.guardianNida ?? '') ?? (reg.guardianNida ?? '');
    _guardianPhone.text = reg.guardianPhone ?? '';
    _guardianEmail.text = reg.guardianEmail ?? '';
    _guardianRelation.text = reg.guardianRelation ?? '';
    _healthNotes.text = reg.healthNotes ?? '';
    _pickupPoint.text = reg.pickupPoint ?? '';

    _fatherLivingStatus = AdmissionOptions.parentLivingStatuses.contains(reg.fatherLivingStatus)
        ? reg.fatherLivingStatus
        : AdmissionOptions.parentLivingStatuses.first;
    _motherLivingStatus = AdmissionOptions.parentLivingStatuses.contains(reg.motherLivingStatus)
        ? reg.motherLivingStatus
        : AdmissionOptions.parentLivingStatuses.first;
    _primaryContact = AdmissionOptions.primaryContacts.contains(reg.primaryContact ?? '')
        ? reg.primaryContact!
        : AdmissionOptions.primaryContacts.first;
    _syncPrimaryContactWithLivingStatus();

    _gender = AdmissionOptions.genders.contains(reg.gender) ? reg.gender : AdmissionOptions.genders.first;
    _studentType = AdmissionOptions.studentTypes.contains(reg.studentType)
        ? reg.studentType
        : AdmissionOptions.studentTypes.first;
    _religion = AdmissionOptions.religions.contains(reg.religion ?? '')
        ? reg.religion!
        : AdmissionOptions.religions.first;
    _studentStatus = reg.studentStatus;
    _className = reg.className;
    _streamName = reg.streamName;
    _route = reg.route;
    _transportRequired = reg.transportRequired;
    _admissionDate = reg.admissionDate;

    final nat = reg.nationality;
    if (nat == null || nat.isEmpty) {
      _nationalityOption = defaultNationality;
    } else if (nationalityOptions.contains(nat)) {
      _nationalityOption = nat;
    } else {
      _nationalityOption = 'Other';
      _nationalityOther.text = nat;
    }
  }

  bool get _fatherAlive => _fatherLivingStatus != 'DECEASED';
  bool get _motherAlive => _motherLivingStatus != 'DECEASED';
  bool get _bothParentsDeceased => !_fatherAlive && !_motherAlive;

  List<String> get _livingPrimaryContacts => [
        if (_fatherAlive) 'FATHER',
        if (_motherAlive) 'MOTHER',
        'GUARDIAN',
      ];

  void _syncPrimaryContactWithLivingStatus() {
    final allowed = _livingPrimaryContacts;
    if (!allowed.contains(_primaryContact)) {
      _primaryContact = allowed.first;
    }
  }

  String? _req(String? v) => v == null || v.trim().isEmpty ? context.l10n.requiredField : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_bothParentsDeceased &&
        ((_guardianFirstName.text.trim().isEmpty && _guardianLastName.text.trim().isEmpty) ||
            _guardianPhone.text.trim().isEmpty)) {
      setState(() => _submitError = 'Guardian name and phone number are required when both parents are deceased.');
      return;
    }

    final classes = ref.read(admissionClassOptionsProvider);
    _className ??= _selectedClass(classes);
    if (_className == null || _className!.isEmpty) {
      setState(() => _submitError = context.l10n.seSelectClassError);
      return;
    }

    final session = ref.read(authSessionProvider);
    if (session == null) {
      setState(() => _submitError = context.l10n.seSessionExpired);
      return;
    }

    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      final registration = StudentRegistration(
        admissionNo: _admissionNo.text.trim(),
        bankControlNumber: _trimOrNull(_bankControlNumber.text),
        firstName: _firstName.text.trim(),
        middleName: _trimOrNull(_middleName.text),
        lastName: _lastName.text.trim(),
        gender: _gender,
        dateOfBirth: _trimOrNull(_dateOfBirth.text),
        nationality: resolveNationality(_nationalityOption, _nationalityOther.text),
        nidaNumber: _nidaOrNull(_nidaNumber.text),
        admissionDate: _admissionDate,
        className: _className!,
        streamName: _streamName ?? AdmissionOptions.streams.first,
        academicYear: _academicYear.text.trim(),
        previousSchool: _trimOrNull(_previousSchool.text),
        previousSchoolHeadmasterPhone: _trimOrNull(_previousSchoolHeadmasterPhone.text),
        religion: _religion,
        studentType: _studentType,
        fatherFirstName: _trimOrNull(_fatherFirstName.text),
        fatherLastName: _trimOrNull(_fatherLastName.text),
        fatherLivingStatus: _fatherLivingStatus,
        fatherNida: _nidaOrNull(_fatherNida.text),
        fatherPhone: _trimOrNull(_fatherPhone.text),
        fatherEmail: _trimOrNull(_fatherEmail.text),
        motherFirstName: _trimOrNull(_motherFirstName.text),
        motherLastName: _trimOrNull(_motherLastName.text),
        motherLivingStatus: _motherLivingStatus,
        motherNida: _nidaOrNull(_motherNida.text),
        motherPhone: _trimOrNull(_motherPhone.text),
        motherEmail: _trimOrNull(_motherEmail.text),
        guardianFirstName: _trimOrNull(_guardianFirstName.text),
        guardianLastName: _trimOrNull(_guardianLastName.text),
        guardianNida: _nidaOrNull(_guardianNida.text),
        guardianPhone: _trimOrNull(_guardianPhone.text),
        guardianEmail: _trimOrNull(_guardianEmail.text),
        guardianRelation: _trimOrNull(_guardianRelation.text),
        primaryContact: _primaryContact,
        healthNotes: _trimOrNull(_healthNotes.text),
        transportRequired: _transportRequired,
        route: _transportRequired ? _route : null,
        pickupPoint: _transportRequired ? _trimOrNull(_pickupPoint.text) : null,
        studentStatus: _studentStatus,
      );

      await ref.read(studentRepositoryProvider).updateStudent(
            id: widget.studentId,
            registration: registration,
            roleHeader: session.primaryRoleCode,
          );

      ref.invalidate(studentsProvider);
      ref.invalidate(studentDetailProvider(widget.studentId));
      ref.invalidate(studentRegistrationForEditProvider(widget.studentId));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.seStudentProfileUpdated)),
      );
      context.go('/students/${widget.studentId}');
    } catch (e) {
      if (mounted) {
        final message = apiErrorMessage(e);
        setState(() => _submitError = message);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String? _trimOrNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _nidaOrNull(String value) => TanzanianNida.normalizeOrNull(value);

  String? _selectedClass(List<String> classes) {
    if (_className != null && classes.contains(_className)) return _className;
    return classes.firstOrNull;
  }

  List<String> get _statusOptions {
    if (AdmissionOptions.studentStatuses.contains(_studentStatus)) {
      return AdmissionOptions.studentStatuses;
    }
    return [...AdmissionOptions.studentStatuses, _studentStatus];
  }

  @override
  Widget build(BuildContext context) {
    final registrationAsync = ref.watch(studentRegistrationForEditProvider(widget.studentId));
    final detailAsync = ref.watch(studentDetailProvider(widget.studentId));
    final classes = ref.watch(admissionClassOptionsProvider);

    return registrationAsync.when(
      loading: () => ErpPageScaffold(
        title: context.l10n.seEditStudentTitle,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => ErpPageScaffold(
        title: context.l10n.seEditStudentTitle,
        child: Center(child: Text(apiErrorMessage(e))),
      ),
      data: (registration) {
        _populateFrom(registration);

        ref.listen<List<String>>(admissionClassOptionsProvider, (_, next) {
          if (_className != null && next.contains(_className)) return;
          final pick = next.firstOrNull;
          if (pick != _className) {
            setState(() => _className = pick);
          }
        });

        final selectedClass = _selectedClass(classes);
        final selectedStream = _streamName ?? AdmissionOptions.streams.first;

        return ErpPageScaffold(
          title: context.l10n.seEditStudentTitle,
          subtitle: context.l10n.seUpdateLearnerProfile('${registration.firstName} ${registration.lastName}'),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_submitError != null) ...[
                  Material(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text(_submitError!)),
                          IconButton(
                            tooltip: context.l10n.seDismiss,
                            onPressed: () => setState(() => _submitError = null),
                            icon: const Icon(Icons.close, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                ErpSectionCard(
                  title: context.l10n.seAdmissionDetails,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _admissionNo,
                        decoration: InputDecoration(labelText: context.l10n.seAdmissionNumber),
                        validator: (v) => v == null || v.trim().isEmpty ? context.l10n.requiredField : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _bankControlNumber,
                        decoration: const InputDecoration(
                          labelText: 'Permanent Bank Control Number (Optional)',
                          hintText: 'e.g. 991230004567',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _academicYear,
                        decoration: InputDecoration(labelText: context.l10n.seAcademicYear),
                        validator: (v) => v == null || v.trim().isEmpty ? context.l10n.requiredField : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AcademicClassDropdown(
                        key: ValueKey('edit-class-$selectedClass-${classes.length}'),
                        value: selectedClass,
                        label: context.l10n.seClassLabel,
                        onChanged: (v) => setState(() => _className = v),
                        validator: (v) => v == null || v.isEmpty ? context.l10n.requiredField : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AcademicStreamsDropdown(
                        value: selectedStream,
                        onChanged: (v) => setState(() => _streamName = v),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _studentType,
                        decoration: InputDecoration(labelText: context.l10n.seStudentType),
                        items: AdmissionOptions.studentTypes
                            .map(
                              (t) => DropdownMenuItem(
                                value: t,
                                child: Text(AdmissionOptions.studentTypeLabels[t] ?? t),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _studentType = v ?? _studentType),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _studentStatus,
                        decoration: InputDecoration(labelText: context.l10n.seStudentStatus),
                        items: _statusOptions
                            .map(
                              (s) => DropdownMenuItem(
                                value: s,
                                child: Text(AdmissionOptions.studentStatusLabels[s] ?? s),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _studentStatus = v ?? _studentStatus),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ErpSectionCard(
                  title: context.l10n.seStudentDetails,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _firstName,
                        decoration: InputDecoration(labelText: context.l10n.seFirstName),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => v == null || v.trim().isEmpty ? context.l10n.requiredField : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _middleName,
                        decoration: InputDecoration(labelText: context.l10n.seMiddleNameOptional),
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _lastName,
                        decoration: InputDecoration(labelText: context.l10n.seLastName),
                        textCapitalization: TextCapitalization.words,
                        validator: (v) => v == null || v.trim().isEmpty ? context.l10n.requiredField : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _gender,
                        decoration: InputDecoration(labelText: context.l10n.hrfGenderLabel),
                        items: AdmissionOptions.genders
                            .map(
                              (g) => DropdownMenuItem(
                                value: g,
                                child: Text(AdmissionOptions.genderLabels[g] ?? g),
                              ),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _gender = v ?? _gender),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpDateField(
                        controller: _dateOfBirth,
                        label: context.l10n.hrfDateOfBirthLabel,
                        lastDate: DateTime.now(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpNationalityField(
                        selected: _nationalityOption,
                        otherController: _nationalityOther,
                        onSelectedChanged: (v) => setState(() => _nationalityOption = v ?? defaultNationality),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpNidaField(
                        controller: _nidaNumber,
                        label: context.l10n.admitNidaOptional,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _religion,
                        decoration: InputDecoration(labelText: context.l10n.seReligion),
                        items: AdmissionOptions.religions
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (v) => setState(() => _religion = v ?? _religion),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _previousSchool,
                        decoration: InputDecoration(labelText: context.l10n.sePreviousSchoolOptional),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpPhoneField(
                        controller: _previousSchoolHeadmasterPhone,
                        label: context.l10n.admitPreviousSchoolHeadmasterPhone,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ErpSectionCard(
                  title: context.l10n.seParentsGuardian,
                  subtitle: _bothParentsDeceased
                      ? 'Both parents are deceased — Guardian details and phone are required'
                      : null,
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        key: ValueKey('edit-primary-$_primaryContact-${_livingPrimaryContacts.join(",")}'),
                        initialValue: _livingPrimaryContacts.contains(_primaryContact)
                            ? _primaryContact
                            : _livingPrimaryContacts.first,
                        decoration: InputDecoration(labelText: context.l10n.admitPrimaryContactRequired),
                        items: _livingPrimaryContacts
                            .map((c) => DropdownMenuItem(value: c, child: Text(AdmissionOptions.primaryContactLabels[c] ?? c)))
                            .toList(),
                        onChanged: (v) => setState(() => _primaryContact = v ?? _primaryContact),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      DropdownButtonFormField<String>(
                        initialValue: _fatherLivingStatus,
                        decoration: InputDecoration(labelText: '${context.l10n.admitFather} — ${context.l10n.admitLivingStatus}'),
                        items: AdmissionOptions.parentLivingStatuses
                            .map((s) => DropdownMenuItem(value: s, child: Text(AdmissionOptions.parentLivingStatusLabels[s] ?? s)))
                            .toList(),
                        onChanged: (v) => setState(() {
                          _fatherLivingStatus = v ?? _fatherLivingStatus;
                          _syncPrimaryContactWithLivingStatus();
                        }),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _fatherFirstName,
                        decoration: InputDecoration(labelText: context.l10n.seFatherFirstName),
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _fatherLastName,
                        decoration: InputDecoration(labelText: context.l10n.seFatherLastName),
                        textCapitalization: TextCapitalization.words,
                      ),
                      if (_fatherAlive) ...[
                        const SizedBox(height: AppSpacing.md),
                        ErpNidaField(controller: _fatherNida, label: context.l10n.admitNidaNumber),
                        const SizedBox(height: AppSpacing.md),
                        ErpPhoneField(controller: _fatherPhone, label: context.l10n.seFatherPhone),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _fatherEmail,
                          decoration: InputDecoration(labelText: context.l10n.seFatherEmailOptional),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      DropdownButtonFormField<String>(
                        initialValue: _motherLivingStatus,
                        decoration: InputDecoration(labelText: '${context.l10n.admitMother} — ${context.l10n.admitLivingStatus}'),
                        items: AdmissionOptions.parentLivingStatuses
                            .map((s) => DropdownMenuItem(value: s, child: Text(AdmissionOptions.parentLivingStatusLabels[s] ?? s)))
                            .toList(),
                        onChanged: (v) => setState(() {
                          _motherLivingStatus = v ?? _motherLivingStatus;
                          _syncPrimaryContactWithLivingStatus();
                        }),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _motherFirstName,
                        decoration: InputDecoration(labelText: context.l10n.seMotherFirstName),
                        textCapitalization: TextCapitalization.words,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _motherLastName,
                        decoration: InputDecoration(labelText: context.l10n.seMotherLastName),
                        textCapitalization: TextCapitalization.words,
                      ),
                      if (_motherAlive) ...[
                        const SizedBox(height: AppSpacing.md),
                        ErpNidaField(controller: _motherNida, label: context.l10n.admitNidaNumber),
                        const SizedBox(height: AppSpacing.md),
                        ErpPhoneField(controller: _motherPhone, label: context.l10n.seMotherPhone),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _motherEmail,
                          decoration: InputDecoration(labelText: context.l10n.admitEmailOptional),
                          keyboardType: TextInputType.emailAddress,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      TextFormField(
                        controller: _guardianFirstName,
                        decoration: InputDecoration(
                          labelText: _bothParentsDeceased
                              ? '${context.l10n.seGuardianFirstNameIfDifferent} *'
                              : context.l10n.seGuardianFirstNameIfDifferent,
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: _bothParentsDeceased ? _req : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _guardianLastName,
                        decoration: InputDecoration(
                          labelText: _bothParentsDeceased
                              ? '${context.l10n.seGuardianLastName} *'
                              : context.l10n.seGuardianLastName,
                        ),
                        textCapitalization: TextCapitalization.words,
                        validator: _bothParentsDeceased ? _req : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpNidaField(controller: _guardianNida, label: context.l10n.admitNidaNumber),
                      const SizedBox(height: AppSpacing.md),
                      ErpPhoneField(
                        controller: _guardianPhone,
                        label: _bothParentsDeceased
                            ? '${context.l10n.seGuardianPhone} *'
                            : context.l10n.seGuardianPhone,
                        validator: _bothParentsDeceased ? _req : null,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _guardianEmail,
                        decoration: InputDecoration(labelText: context.l10n.admitEmailOptional),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _guardianRelation,
                        decoration: InputDecoration(labelText: context.l10n.seGuardianRelation),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                StudentDocumentsSection(
                  studentId: widget.studentId,
                  documents: detailAsync.value?.documents ?? const [],
                  onChanged: () => ref.invalidate(studentDetailProvider(widget.studentId)),
                ),
                const SizedBox(height: AppSpacing.lg),
                ErpSectionCard(
                  title: context.l10n.seHealthTransport,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _healthNotes,
                        decoration: InputDecoration(labelText: context.l10n.seHealthNotesOptional),
                        maxLines: 2,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(context.l10n.seRequiresSchoolTransport),
                        value: _transportRequired,
                        onChanged: (v) => setState(() => _transportRequired = v),
                      ),
                      if (_transportRequired) ...[
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          initialValue: _route ?? AdmissionOptions.routes.first,
                          decoration: InputDecoration(labelText: context.l10n.seRoute),
                          items: AdmissionOptions.routes
                              .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                              .toList(),
                          onChanged: (v) => setState(() => _route = v),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _pickupPoint,
                          decoration: InputDecoration(labelText: context.l10n.sePickupPoint),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: _submitting ? null : () => context.go('/students/${widget.studentId}'),
                      child: Text(context.l10n.cancel),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    FilledButton(
                      onPressed: _submitting ? null : _submit,
                      child: _submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(context.l10n.seSaveChanges),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        );
      },
    );
  }
}
