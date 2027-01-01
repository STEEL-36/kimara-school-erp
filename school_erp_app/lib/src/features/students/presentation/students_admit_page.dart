import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/admission_file_field.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_admission_documents_panel.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_streams_dropdown.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/features/students/providers/student_provider.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_nida.dart';
import 'package:school_erp_app/src/shared/widgets/erp_date_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_nida_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_nationality_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_phone_field.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StudentsAdmitPage extends ConsumerStatefulWidget {
  const StudentsAdmitPage({super.key});

  @override
  ConsumerState<StudentsAdmitPage> createState() => _StudentsAdmitPageState();
}

class _StudentsAdmitPageState extends ConsumerState<StudentsAdmitPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TabController _tabs;

  final _admissionNo = TextEditingController();
  final _bankControlNumber = TextEditingController();
  final _firstName = TextEditingController();
  final _middleName = TextEditingController();
  final _lastName = TextEditingController();
  final _dateOfBirth = TextEditingController();
  final _nationalityOther = TextEditingController();
  final _nidaNumber = TextEditingController();
  final _birthCertificateNo = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _district = TextEditingController();
  final _ward = TextEditingController();
  final _previousSchool = TextEditingController();
  final _previousSchoolHeadmasterPhone = TextEditingController();
  final _fatherFirstName = TextEditingController();
  final _fatherMiddleName = TextEditingController();
  final _fatherLastName = TextEditingController();
  final _fatherPhone = TextEditingController();
  final _fatherEmail = TextEditingController();
  final _fatherOccupation = TextEditingController();
  final _fatherNida = TextEditingController();
  final _motherFirstName = TextEditingController();
  final _motherMiddleName = TextEditingController();
  final _motherLastName = TextEditingController();
  final _motherPhone = TextEditingController();
  final _motherEmail = TextEditingController();
  final _motherOccupation = TextEditingController();
  final _motherNida = TextEditingController();
  final _guardianFirstName = TextEditingController();
  final _guardianMiddleName = TextEditingController();
  final _guardianLastName = TextEditingController();
  final _guardianPhone = TextEditingController();
  final _guardianEmail = TextEditingController();
  final _guardianNida = TextEditingController();
  final _guardianRelation = TextEditingController();
  final _emergencyName = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _emergencyRelation = TextEditingController();
  final _healthNotes = TextEditingController();
  final _pickupPoint = TextEditingController();
  final _academicYear = TextEditingController();

  var _gender = AdmissionOptions.genders.first;
  var _studentType = AdmissionOptions.studentTypes.first;
  var _religion = AdmissionOptions.religions.first;
  var _nationalityOption = defaultNationality;
  var _bloodGroup = AdmissionOptions.bloodGroups.last;
  var _transferStatus = AdmissionOptions.transferStatuses.first;
  var _primaryContact = AdmissionOptions.primaryContacts.first;
  var _fatherLivingStatus = AdmissionOptions.parentLivingStatuses.first;
  var _motherLivingStatus = AdmissionOptions.parentLivingStatuses.first;
  String? _className;
  String? _streamName;
  String? _region;
  String? _route;
  var _transportRequired = false;
  var _submitting = false;
  String? _submitError;
  String? _passportError;
  String? _birthCertError;
  String? _transferLetterError;

  final _admissionDocuments = <String, PickedAdmissionFile?>{
    'PASSPORT_PHOTO': null,
    'BIRTH_CERTIFICATE': null,
    'CLINIC_CARD': null,
    'TRANSFER_LETTER': null,
    'MEDICAL_REPORT': null,
    'FATHER_ID': null,
    'MOTHER_ID': null,
    'GUARDIAN_ID': null,
  };

  bool get _isTransfer => _transferStatus != 'NOT_APPLICABLE';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 5, vsync: this);
    _admissionNo.text = 'ADM-${DateTime.now().millisecondsSinceEpoch}';
    final year = DateTime.now().year;
    _academicYear.text = '$year/${year + 1}';
    _region = AdmissionOptions.tanzaniaRegions.first;
  }

  @override
  void dispose() {
    _tabs.dispose();
    for (final c in [
      _admissionNo, _bankControlNumber, _firstName, _middleName, _lastName, _dateOfBirth, _nationalityOther,
      _nidaNumber, _birthCertificateNo, _phone, _email, _address, _district, _ward,
      _previousSchool, _previousSchoolHeadmasterPhone, _fatherFirstName, _fatherMiddleName, _fatherLastName, _fatherPhone,
      _fatherEmail, _fatherOccupation, _fatherNida, _motherFirstName, _motherMiddleName,
      _motherLastName, _motherPhone, _motherEmail, _motherOccupation, _motherNida,
      _guardianFirstName, _guardianMiddleName, _guardianLastName, _guardianPhone,
      _guardianEmail, _guardianNida, _guardianRelation, _emergencyName, _emergencyPhone, _emergencyRelation,
      _healthNotes, _pickupPoint, _academicYear,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v) => v == null || v.trim().isEmpty ? context.l10n.requiredField : null;

  String? _trimOrNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _nidaOrNull(String value) => TanzanianNida.normalizeOrNull(value);

  bool _validateDocuments() {
    _passportError = _admissionDocuments['PASSPORT_PHOTO'] == null ? context.l10n.admitDocStudentPassportRequired : null;
    _birthCertError = _admissionDocuments['BIRTH_CERTIFICATE'] == null ? context.l10n.admitDocBirthCertificateRequired : null;
    _transferLetterError = _isTransfer && _admissionDocuments['TRANSFER_LETTER'] == null
        ? context.l10n.admitDocTransferLetterRequired
        : null;

    final ok = _passportError == null && _birthCertError == null && _transferLetterError == null;
    setState(() {});
    return ok;
  }

  String? _nationalityValidator() {
    final nationality = resolveNationality(_nationalityOption, _nationalityOther.text);
    if (nationality.isEmpty || nationality == 'Other') return context.l10n.admitSpecifyNationality;
    return null;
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

  String? _validateParentGuardianRules() {
    if (_primaryContact == 'FATHER' && !_fatherAlive) {
      return 'Primary contact cannot be Father when Father is marked deceased.';
    }
    if (_primaryContact == 'MOTHER' && !_motherAlive) {
      return 'Primary contact cannot be Mother when Mother is marked deceased.';
    }
    if (_bothParentsDeceased) {
      final hasName = _guardianFirstName.text.trim().isNotEmpty || _guardianLastName.text.trim().isNotEmpty;
      final hasPhone = _guardianPhone.text.trim().isNotEmpty;
      if (!hasName || !hasPhone) {
        return 'Guardian name and phone number are required when both parents are deceased.';
      }
    } else {
      final hasLivingPhone =
          (_fatherAlive && _fatherPhone.text.trim().isNotEmpty) ||
          (_motherAlive && _motherPhone.text.trim().isNotEmpty) ||
          _guardianPhone.text.trim().isNotEmpty;
      if (!hasLivingPhone) {
        return 'Provide at least one phone number for a living parent or guardian.';
      }
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final parentError = _validateParentGuardianRules();
    if (parentError != null) {
      setState(() => _submitError = parentError);
      _tabs.animateTo(2);
      return;
    }
    final nationalityError = _nationalityValidator();
    if (nationalityError != null) {
      setState(() => _submitError = nationalityError);
      _tabs.animateTo(1);
      return;
    }
    if (!_validateDocuments()) {
      setState(() => _submitError = context.l10n.admitStudentCompleteRequiredUploads);
      if (_passportError != null || _birthCertError != null) {
        _tabs.animateTo(1);
      } else {
        _tabs.animateTo(3);
      }
      return;
    }

    final classes = ref.read(admissionClassOptionsProvider);
    _className ??= _selectedClass(classes);
    if (_className == null || _className!.isEmpty) {
      setState(() => _submitError = context.l10n.admitStudentSelectClass);
      return;
    }

    final session = ref.read(authSessionProvider);
    if (session == null) {
      setState(() => _submitError = context.l10n.admitStudentSessionExpired);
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
        dateOfBirth: _dateOfBirth.text.trim(),
        nationality: resolveNationality(_nationalityOption, _nationalityOther.text),
        nidaNumber: _nidaOrNull(_nidaNumber.text),
        birthCertificateNo: _trimOrNull(_birthCertificateNo.text),
        bloodGroup: _bloodGroup == 'UNKNOWN' ? null : _bloodGroup,
        phone: _trimOrNull(_phone.text),
        email: _trimOrNull(_email.text),
        address: _trimOrNull(_address.text),
        region: _region,
        district: _trimOrNull(_district.text),
        ward: _trimOrNull(_ward.text),
        admissionDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        className: _className!,
        streamName: _streamName ?? AdmissionOptions.streams.first,
        academicYear: _academicYear.text.trim(),
        previousSchool: _trimOrNull(_previousSchool.text),
        previousSchoolHeadmasterPhone: _trimOrNull(_previousSchoolHeadmasterPhone.text),
        transferStatus: _transferStatus,
        religion: _religion,
        studentType: _studentType,
        fatherFirstName: _trimOrNull(_fatherFirstName.text),
        fatherMiddleName: _trimOrNull(_fatherMiddleName.text),
        fatherLastName: _trimOrNull(_fatherLastName.text),
        fatherOccupation: _trimOrNull(_fatherOccupation.text),
        fatherLivingStatus: _fatherLivingStatus,
        fatherNida: _nidaOrNull(_fatherNida.text),
        fatherPhone: _trimOrNull(_fatherPhone.text),
        fatherEmail: _trimOrNull(_fatherEmail.text),
        motherFirstName: _trimOrNull(_motherFirstName.text),
        motherMiddleName: _trimOrNull(_motherMiddleName.text),
        motherLastName: _trimOrNull(_motherLastName.text),
        motherOccupation: _trimOrNull(_motherOccupation.text),
        motherLivingStatus: _motherLivingStatus,
        motherNida: _nidaOrNull(_motherNida.text),
        motherPhone: _trimOrNull(_motherPhone.text),
        motherEmail: _trimOrNull(_motherEmail.text),
        guardianFirstName: _trimOrNull(_guardianFirstName.text),
        guardianMiddleName: _trimOrNull(_guardianMiddleName.text),
        guardianLastName: _trimOrNull(_guardianLastName.text),
        guardianPhone: _trimOrNull(_guardianPhone.text),
        guardianEmail: _trimOrNull(_guardianEmail.text),
        guardianNida: _nidaOrNull(_guardianNida.text),
        guardianRelation: _trimOrNull(_guardianRelation.text),
        primaryContact: _primaryContact,
        emergencyContactName: _trimOrNull(_emergencyName.text),
        emergencyContactPhone: _trimOrNull(_emergencyPhone.text),
        emergencyContactRelation: _trimOrNull(_emergencyRelation.text),
        healthNotes: _trimOrNull(_healthNotes.text),
        transportRequired: _transportRequired,
        route: _transportRequired ? _route : null,
        pickupPoint: _transportRequired ? _trimOrNull(_pickupPoint.text) : null,
        studentStatus: 'PENDING_APPROVAL',
      );

      final created = await ref.read(studentRepositoryProvider).createStudent(
            registration: registration,
            roleHeader: session.primaryRoleCode,
          );

      final studentId = created['id']?.toString();
      if (studentId != null && studentId.isNotEmpty) {
        await uploadAdmissionDocuments(
          upload: ref.read(studentRepositoryProvider).uploadDocument,
          studentId: studentId,
          files: _admissionDocuments,
        );
      }

      ref.invalidate(studentsProvider);
      await ref.read(studentsProvider.future);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.admitStudentSuccessPendingApproval)),
      );

      if (studentId != null && studentId.isNotEmpty) {
        context.go('/students/$studentId/admission-confirmation');
      } else {
        context.go('/students');
      }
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

  String? _selectedClass(List<String> classes) {
    if (_className != null && classes.contains(_className)) return _className;
    return classes.firstOrNull;
  }

  Widget _scroll(List<Widget> children) => SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      );

  @override
  Widget build(BuildContext context) {
    final classes = ref.watch(admissionClassOptionsProvider);
    final selectedClass = _selectedClass(classes);
    final selectedStream = _streamName ?? AdmissionOptions.streams.first;

    ref.listen<List<String>>(admissionClassOptionsProvider, (_, next) {
      if (_className != null && next.contains(_className)) return;
      final pick = next.firstOrNull;
      if (pick != _className) {
        setState(() => _className = pick);
      }
    });

    return ErpPageScaffold(
      scrollable: false,
      scrollBody: false,
      title: context.l10n.admitStudentTitle,
      subtitle: context.l10n.admitStudentSubtitle,
      actions: [
        FilledButton(
          onPressed: _submitting ? null : _submit,
          child: _submitting
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(context.l10n.admitStudentAction),
        ),
      ],
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            if (_submitError != null)
              Material(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Theme.of(context).colorScheme.error, size: 18),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: Text(_submitError!, style: Theme.of(context).textTheme.bodySmall)),
                      IconButton(
                        onPressed: () => setState(() => _submitError = null),
                        icon: const Icon(Icons.close, size: 16),
                      ),
                    ],
                  ),
                ),
              ),
            TabBar(
              controller: _tabs,
              isScrollable: true,
              tabs: [
                Tab(text: context.l10n.admitTabAdmission),
                Tab(text: context.l10n.admitTabStudent),
                Tab(text: context.l10n.admitTabParents),
                Tab(text: context.l10n.admitTabAcademic),
                Tab(text: context.l10n.admitTabHealthTransport),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabs,
                children: [
                  _admissionTab(classes, selectedClass, selectedStream),
                  _studentTab(),
                  _parentsTab(),
                  _academicTab(),
                  _healthTransportTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _admissionTab(List<String> classes, String? selectedClass, String selectedStream) => _scroll([
        ErpSectionCard(
          title: context.l10n.admitAdmissionDetails,
          subtitle: context.l10n.admitAdmissionDetailsSubtitle,
          child: Column(
            children: [
              TextFormField(
                controller: _admissionNo,
                decoration: InputDecoration(labelText: context.l10n.admitAdmissionNumber),
                validator: _req,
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
                decoration: InputDecoration(labelText: context.l10n.admitAcademicYear, hintText: '2026/2027'),
                validator: _req,
              ),
              const SizedBox(height: AppSpacing.md),
              AcademicClassDropdown(
                key: ValueKey('admit-class-$selectedClass-${classes.length}'),
                value: selectedClass,
                label: context.l10n.admitClass,
                onChanged: (v) => setState(() => _className = v),
                validator: _req,
              ),
              const SizedBox(height: AppSpacing.md),
              AcademicStreamsDropdown(
                value: selectedStream,
                onChanged: (v) => setState(() => _streamName = v),
                validator: _req,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _studentType,
                decoration: InputDecoration(labelText: context.l10n.admitStudentType),
                items: AdmissionOptions.studentTypes
                    .map((t) => DropdownMenuItem(value: t, child: Text(AdmissionOptions.studentTypeLabels[t] ?? t)))
                    .toList(),
                onChanged: (v) => setState(() => _studentType = v ?? _studentType),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _transferStatus,
                decoration: InputDecoration(
                  labelText: context.l10n.admitAdmissionType,
                  helperText: context.l10n.admitAdmissionTypeHelp,
                ),
                items: AdmissionOptions.transferStatuses
                    .map((t) => DropdownMenuItem(value: t, child: Text(AdmissionOptions.transferStatusLabels[t] ?? t)))
                    .toList(),
                onChanged: (v) => setState(() => _transferStatus = v ?? _transferStatus),
              ),
            ],
          ),
        ),
      ]);

  Widget _studentTab() => _scroll([
        ErpSectionCard(
          title: context.l10n.hmPersonalDetails,
          child: Column(
            children: [
              TextFormField(
                controller: _firstName,
                decoration: InputDecoration(labelText: context.l10n.admitFirstName),
                textCapitalization: TextCapitalization.words,
                validator: _req,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _middleName,
                decoration: InputDecoration(labelText: context.l10n.admitMiddleName),
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _lastName,
                decoration: InputDecoration(labelText: context.l10n.admitLastName),
                textCapitalization: TextCapitalization.words,
                validator: _req,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _gender,
                decoration: InputDecoration(labelText: context.l10n.admitGender),
                items: AdmissionOptions.genders
                    .map((g) => DropdownMenuItem(value: g, child: Text(AdmissionOptions.genderLabels[g] ?? g)))
                    .toList(),
                onChanged: (v) => setState(() => _gender = v ?? _gender),
              ),
              const SizedBox(height: AppSpacing.md),
              ErpDateField(
                controller: _dateOfBirth,
                label: context.l10n.admitDateOfBirth,
                lastDate: DateTime.now(),
                validator: _req,
              ),
              const SizedBox(height: AppSpacing.md),
              ErpNationalityField(
                selected: _nationalityOption,
                otherController: _nationalityOther,
                label: '${context.l10n.admissionNationality} *',
                onSelectedChanged: (v) => setState(() => _nationalityOption = v ?? defaultNationality),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _religion,
                decoration: InputDecoration(labelText: context.l10n.admitReligion),
                items: AdmissionOptions.religions.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                onChanged: (v) => setState(() => _religion = v ?? _religion),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _bloodGroup,
                decoration: InputDecoration(labelText: context.l10n.hmBloodGroup),
                items: AdmissionOptions.bloodGroups.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
                onChanged: (v) => setState(() => _bloodGroup = v ?? _bloodGroup),
              ),
              const SizedBox(height: AppSpacing.md),
              ErpNidaField(
                controller: _nidaNumber,
                label: context.l10n.admitNidaOptional,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _birthCertificateNo,
                decoration: InputDecoration(labelText: context.l10n.admitBirthEntryOptional),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.admitContactResidence,
          subtitle: context.l10n.admitContactResidenceSubtitle,
          child: Column(
            children: [
              ErpPhoneField(controller: _phone, label: context.l10n.admitStudentMobileOptional),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _email,
                decoration: InputDecoration(labelText: context.l10n.admitStudentEmailOptional),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _address,
                decoration: InputDecoration(labelText: context.l10n.admitPhysicalAddress),
                maxLines: 2,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _region,
                decoration: InputDecoration(labelText: context.l10n.hmRegion),
                items: AdmissionOptions.tanzaniaRegions
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) => setState(() => _region = v),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _district, decoration: InputDecoration(labelText: context.l10n.admitDistrict)),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _ward, decoration: InputDecoration(labelText: context.l10n.admitWard)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        StudentAdmissionStudentDocsPanel(
          files: _admissionDocuments,
          onChanged: () => setState(() {
            _passportError = null;
            _birthCertError = null;
          }),
          passportError: _passportError,
          birthCertError: _birthCertError,
        ),
      ]);

  Widget _parentsTab() {
    final allowedPrimary = _livingPrimaryContacts;
    final effectivePrimary = allowedPrimary.contains(_primaryContact) ? _primaryContact : allowedPrimary.first;
    return _scroll([
        ErpSectionCard(
          title: context.l10n.admitPrimaryContact,
          subtitle: context.l10n.admitPrimaryContactSubtitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                key: ValueKey('admit-primary-$effectivePrimary-${allowedPrimary.join(",")}'),
                initialValue: effectivePrimary,
                decoration: InputDecoration(labelText: context.l10n.admitPrimaryContactRequired),
                items: allowedPrimary
                    .map((c) => DropdownMenuItem(value: c, child: Text(AdmissionOptions.primaryContactLabels[c] ?? c)))
                    .toList(),
                onChanged: (v) => setState(() => _primaryContact = v ?? effectivePrimary),
              ),
              if (_bothParentsDeceased) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Both parents are marked deceased. Guardian details and phone are required below.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.primary),
                ),
              ] else if (!_fatherAlive || !_motherAlive) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'A deceased parent cannot be selected for Parent Portal access; contact fields are optional for a deceased parent.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.admitFather,
          subtitle: _fatherAlive ? context.l10n.admitParentSectionSubtitle : 'Marked deceased — contact fields are optional',
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _fatherLivingStatus,
                decoration: InputDecoration(labelText: context.l10n.admitLivingStatus),
                items: AdmissionOptions.parentLivingStatuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(AdmissionOptions.parentLivingStatusLabels[s] ?? s)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _fatherLivingStatus = v ?? _fatherLivingStatus;
                  _syncPrimaryContactWithLivingStatus();
                }),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _fatherFirstName, decoration: InputDecoration(labelText: context.l10n.hmFirstName), textCapitalization: TextCapitalization.words),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _fatherMiddleName, decoration: InputDecoration(labelText: context.l10n.admitMiddleName), textCapitalization: TextCapitalization.words),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _fatherLastName, decoration: InputDecoration(labelText: context.l10n.hmLastName), textCapitalization: TextCapitalization.words),
              if (_fatherAlive) ...[
                const SizedBox(height: AppSpacing.md),
                ErpNidaField(controller: _fatherNida, label: context.l10n.admitNidaNumber),
                const SizedBox(height: AppSpacing.md),
                ErpPhoneField(controller: _fatherPhone, label: context.l10n.admitMobilePhone),
                const SizedBox(height: AppSpacing.md),
                TextFormField(controller: _fatherEmail, decoration: InputDecoration(labelText: context.l10n.admitEmailOptional), keyboardType: TextInputType.emailAddress),
                const SizedBox(height: AppSpacing.md),
                TextFormField(controller: _fatherOccupation, decoration: InputDecoration(labelText: context.l10n.admitOccupation)),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.admitMother,
          subtitle: _motherAlive ? context.l10n.admitMotherSectionSubtitle : 'Marked deceased — contact fields are optional',
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _motherLivingStatus,
                decoration: InputDecoration(labelText: context.l10n.admitLivingStatus),
                items: AdmissionOptions.parentLivingStatuses
                    .map((s) => DropdownMenuItem(value: s, child: Text(AdmissionOptions.parentLivingStatusLabels[s] ?? s)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _motherLivingStatus = v ?? _motherLivingStatus;
                  _syncPrimaryContactWithLivingStatus();
                }),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _motherFirstName, decoration: InputDecoration(labelText: context.l10n.hmFirstName), textCapitalization: TextCapitalization.words),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _motherMiddleName, decoration: InputDecoration(labelText: context.l10n.admitMiddleName), textCapitalization: TextCapitalization.words),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _motherLastName, decoration: InputDecoration(labelText: context.l10n.hmLastName), textCapitalization: TextCapitalization.words),
              if (_motherAlive) ...[
                const SizedBox(height: AppSpacing.md),
                ErpNidaField(controller: _motherNida, label: context.l10n.admitNidaNumber),
                const SizedBox(height: AppSpacing.md),
                ErpPhoneField(controller: _motherPhone, label: context.l10n.admitMobilePhone),
                const SizedBox(height: AppSpacing.md),
                TextFormField(controller: _motherEmail, decoration: InputDecoration(labelText: context.l10n.admitEmailOptional), keyboardType: TextInputType.emailAddress),
                const SizedBox(height: AppSpacing.md),
                TextFormField(controller: _motherOccupation, decoration: InputDecoration(labelText: context.l10n.admitOccupation)),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: _bothParentsDeceased ? 'Guardian (Required) *' : context.l10n.admitGuardianIfDifferent,
          subtitle: _bothParentsDeceased
              ? 'Both parents are deceased — enter the guardian responsible for the student'
              : context.l10n.admitGuardianSectionSubtitle,
          child: Column(
            children: [
              TextFormField(
                controller: _guardianFirstName,
                decoration: InputDecoration(
                  labelText: _bothParentsDeceased ? '${context.l10n.hmFirstName} *' : context.l10n.hmFirstName,
                ),
                textCapitalization: TextCapitalization.words,
                validator: _bothParentsDeceased ? _req : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _guardianMiddleName, decoration: InputDecoration(labelText: context.l10n.admitMiddleName), textCapitalization: TextCapitalization.words),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _guardianLastName,
                decoration: InputDecoration(
                  labelText: _bothParentsDeceased ? '${context.l10n.hmLastName} *' : context.l10n.hmLastName,
                ),
                textCapitalization: TextCapitalization.words,
                validator: _bothParentsDeceased ? _req : null,
              ),
              const SizedBox(height: AppSpacing.md),
              ErpNidaField(controller: _guardianNida, label: context.l10n.admitNidaNumber),
              const SizedBox(height: AppSpacing.md),
              ErpPhoneField(
                controller: _guardianPhone,
                label: _bothParentsDeceased ? '${context.l10n.admitMobilePhone} *' : context.l10n.admitMobilePhone,
                validator: _bothParentsDeceased ? _req : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _guardianEmail, decoration: InputDecoration(labelText: context.l10n.admitEmailOptional), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _guardianRelation, decoration: InputDecoration(labelText: context.l10n.admitRelationshipToStudent)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.admitEmergencyContact,
          subtitle: context.l10n.admitEmergencyContactSubtitle,
          child: Column(
            children: [
              TextFormField(controller: _emergencyName, decoration: InputDecoration(labelText: context.l10n.studentsColumnName)),
              const SizedBox(height: AppSpacing.md),
              ErpPhoneField(controller: _emergencyPhone, label: context.l10n.admitPhone),
              const SizedBox(height: AppSpacing.md),
              TextFormField(controller: _emergencyRelation, decoration: InputDecoration(labelText: context.l10n.admitRelationship)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        StudentAdmissionParentIdPanel(
          files: _admissionDocuments,
          onChanged: () => setState(() {}),
        ),
      ]);
  }

  Widget _academicTab() => _scroll([
        ErpSectionCard(
          title: context.l10n.admitPreviousSchooling,
          child: Column(
            children: [
              TextFormField(
                controller: _previousSchool,
                decoration: InputDecoration(
                  labelText: _isTransfer ? context.l10n.admitPreviousSchool : context.l10n.admitPreviousSchoolOptional,
                  hintText: context.l10n.admitPreviousSchoolHint,
                ),
                validator: _isTransfer ? _req : null,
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
        StudentAdmissionAcademicDocsPanel(
          files: _admissionDocuments,
          onChanged: () => setState(() => _transferLetterError = null),
          isTransfer: _isTransfer,
          transferLetterError: _transferLetterError,
        ),
      ]);

  Widget _healthTransportTab() => _scroll([
        ErpSectionCard(
          title: context.l10n.navHealth,
          child: TextFormField(
            controller: _healthNotes,
            decoration: InputDecoration(
              labelText: context.l10n.admitHealthNotes,
              hintText: context.l10n.admitHealthNotesHint,
            ),
            maxLines: 3,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        ErpSectionCard(
          title: context.l10n.admitSchoolTransport,
          child: Column(
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.admitRequiresSchoolTransport),
                value: _transportRequired,
                onChanged: (v) => setState(() => _transportRequired = v),
              ),
              if (_transportRequired) ...[
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _route ?? AdmissionOptions.routes.first,
                  decoration: InputDecoration(labelText: context.l10n.admitPreferredRoute),
                  items: AdmissionOptions.routes.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                  onChanged: (v) => setState(() => _route = v),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(controller: _pickupPoint, decoration: InputDecoration(labelText: context.l10n.admitPickupPoint)),
              ],
            ],
          ),
        ),
      ]);
}
