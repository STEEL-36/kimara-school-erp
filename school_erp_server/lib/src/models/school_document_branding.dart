/// Letterhead and titles for printable school documents (forms, gate passes).
class SchoolDocumentBranding {
  const SchoolDocumentBranding({
    this.letterheadAddress = '',
    this.registrationNumber = '',
    this.documentFooterText = '',
    this.admissionFormTitle = '',
    this.admissionFormFooter = '',
    this.staffFormTitle = '',
    this.staffFormFooter = '',
    this.gatePassTitle = '',
    this.gatePassNotice = '',
    this.showLogoOnDocuments = true,
  });

  final String letterheadAddress;
  final String registrationNumber;
  final String documentFooterText;
  final String admissionFormTitle;
  final String admissionFormFooter;
  final String staffFormTitle;
  final String staffFormFooter;
  final String gatePassTitle;
  final String gatePassNotice;
  final bool showLogoOnDocuments;

  static const defaultAdmissionTitle = 'Student Admission Confirmation';
  static const defaultStaffTitle = 'Employee Profile';
  static const defaultStaffEnrollmentTitle = 'Employee Enrollment Confirmation';
  static const defaultGatePassTitle = 'Student Gate Pass';
  static const defaultFooter =
      'This is a computer-generated document from School ERP.';
  static const defaultGatePassNotice =
      'Present this pass at the school gate. Valid only for the departure and return dates shown.';

  factory SchoolDocumentBranding.defaults() => const SchoolDocumentBranding(
        documentFooterText: defaultFooter,
        admissionFormTitle: defaultAdmissionTitle,
        staffFormTitle: defaultStaffTitle,
        gatePassTitle: defaultGatePassTitle,
        gatePassNotice: defaultGatePassNotice,
      );

  String resolvedAdmissionTitle() =>
      admissionFormTitle.trim().isEmpty ? defaultAdmissionTitle : admissionFormTitle.trim();

  String resolvedStaffTitle() =>
      staffFormTitle.trim().isEmpty ? defaultStaffTitle : staffFormTitle.trim();

  String resolvedStaffEnrollmentTitle() =>
      staffFormTitle.trim().isEmpty ? defaultStaffEnrollmentTitle : staffFormTitle.trim();

  String resolvedGatePassTitle() =>
      gatePassTitle.trim().isEmpty ? defaultGatePassTitle : gatePassTitle.trim();

  String resolvedFooter() =>
      documentFooterText.trim().isEmpty ? defaultFooter : documentFooterText.trim();

  String resolvedGatePassNotice() =>
      gatePassNotice.trim().isEmpty ? defaultGatePassNotice : gatePassNotice.trim();

  Map<String, dynamic> toJson() => {
        'letterheadAddress': letterheadAddress,
        'registrationNumber': registrationNumber,
        'documentFooterText': documentFooterText,
        'admissionFormTitle': admissionFormTitle,
        'admissionFormFooter': admissionFormFooter,
        'staffFormTitle': staffFormTitle,
        'staffFormFooter': staffFormFooter,
        'gatePassTitle': gatePassTitle,
        'gatePassNotice': gatePassNotice,
        'showLogoOnDocuments': showLogoOnDocuments,
      };

  factory SchoolDocumentBranding.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return SchoolDocumentBranding.defaults();
    return SchoolDocumentBranding(
      letterheadAddress: json['letterheadAddress'] as String? ?? '',
      registrationNumber: json['registrationNumber'] as String? ?? '',
      documentFooterText: json['documentFooterText'] as String? ?? '',
      admissionFormTitle: json['admissionFormTitle'] as String? ?? '',
      admissionFormFooter: json['admissionFormFooter'] as String? ?? '',
      staffFormTitle: json['staffFormTitle'] as String? ?? '',
      staffFormFooter: json['staffFormFooter'] as String? ?? '',
      gatePassTitle: json['gatePassTitle'] as String? ?? '',
      gatePassNotice: json['gatePassNotice'] as String? ?? '',
      showLogoOnDocuments: json['showLogoOnDocuments'] as bool? ?? true,
    );
  }

  SchoolDocumentBranding merge(SchoolDocumentBranding? patch) {
    if (patch == null) return this;
    return SchoolDocumentBranding(
      letterheadAddress: patch.letterheadAddress.isNotEmpty ? patch.letterheadAddress : letterheadAddress,
      registrationNumber: patch.registrationNumber.isNotEmpty ? patch.registrationNumber : registrationNumber,
      documentFooterText: patch.documentFooterText.isNotEmpty ? patch.documentFooterText : documentFooterText,
      admissionFormTitle: patch.admissionFormTitle.isNotEmpty ? patch.admissionFormTitle : admissionFormTitle,
      admissionFormFooter: patch.admissionFormFooter.isNotEmpty ? patch.admissionFormFooter : admissionFormFooter,
      staffFormTitle: patch.staffFormTitle.isNotEmpty ? patch.staffFormTitle : staffFormTitle,
      staffFormFooter: patch.staffFormFooter.isNotEmpty ? patch.staffFormFooter : staffFormFooter,
      gatePassTitle: patch.gatePassTitle.isNotEmpty ? patch.gatePassTitle : gatePassTitle,
      gatePassNotice: patch.gatePassNotice.isNotEmpty ? patch.gatePassNotice : gatePassNotice,
      showLogoOnDocuments: patch.showLogoOnDocuments,
    );
  }

  SchoolDocumentBranding copyWith({
    String? letterheadAddress,
    String? registrationNumber,
    String? documentFooterText,
    String? admissionFormTitle,
    String? admissionFormFooter,
    String? staffFormTitle,
    String? staffFormFooter,
    String? gatePassTitle,
    String? gatePassNotice,
    bool? showLogoOnDocuments,
  }) {
    return SchoolDocumentBranding(
      letterheadAddress: letterheadAddress ?? this.letterheadAddress,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      documentFooterText: documentFooterText ?? this.documentFooterText,
      admissionFormTitle: admissionFormTitle ?? this.admissionFormTitle,
      admissionFormFooter: admissionFormFooter ?? this.admissionFormFooter,
      staffFormTitle: staffFormTitle ?? this.staffFormTitle,
      staffFormFooter: staffFormFooter ?? this.staffFormFooter,
      gatePassTitle: gatePassTitle ?? this.gatePassTitle,
      gatePassNotice: gatePassNotice ?? this.gatePassNotice,
      showLogoOnDocuments: showLogoOnDocuments ?? this.showLogoOnDocuments,
    );
  }
}
