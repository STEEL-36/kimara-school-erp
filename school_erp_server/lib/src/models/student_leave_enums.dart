/// Student leave type.
enum LeaveType {
  dayScholar('DAY_SCHOLAR', 'dayScholar'),
  boarding('BOARDING', 'boarding');

  const LeaveType(this.apiCode, this.code);
  final String apiCode;
  final String code;

  static LeaveType? fromRaw(String? raw) {
    if (raw == null) return null;
    final u = raw.toUpperCase();
    for (final v in LeaveType.values) {
      if (v.apiCode == u || v.code == raw) return v;
    }
    return null;
  }
}

/// Leave reason categories.
enum LeaveReason {
  funeral('FUNERAL', 'funeral'),
  medical('MEDICAL', 'medical'),
  medicalAppointment('MEDICAL_APPOINTMENT', 'medical'),
  hospitalTreatment('HOSPITAL_TREATMENT', 'medical'),
  familyEmergency('FAMILY_EMERGENCY', 'familyEmergency'),
  courtAppearance('COURT_APPEARANCE', 'courtAppearance'),
  religiousEvent('RELIGIOUS_EVENT', 'religiousEvent'),
  other('OTHER', 'other');

  const LeaveReason(this.apiCode, this.code);
  final String apiCode;
  final String code;

  static LeaveReason? fromRaw(String? raw) {
    if (raw == null) return null;
    final u = raw.toUpperCase();
    for (final v in LeaveReason.values) {
      if (v.apiCode == u || v.code == raw) return v;
    }
    return null;
  }

  static bool isMedical(String? raw) {
    final r = fromRaw(raw);
    return r == LeaveReason.medical ||
        r == LeaveReason.medicalAppointment ||
        r == LeaveReason.hospitalTreatment ||
        raw?.toUpperCase().contains('MEDICAL') == true ||
        raw?.toUpperCase().contains('HOSPITAL') == true;
  }
}

/// Leave request lifecycle status.
enum LeaveStatus {
  pending('PENDING', 'pending'),
  underReview('UNDER_REVIEW', 'underReview'),
  approved('APPROVED', 'approved'),
  rejected('REJECTED', 'rejected'),
  studentReleased('STUDENT_RELEASED', 'studentReleased'),
  studentReturned('RETURNED', 'studentReturned'),
  closed('CLOSED', 'closed');

  const LeaveStatus(this.apiCode, this.code);
  final String apiCode;
  final String code;

  static LeaveStatus? fromRaw(String? raw) {
    if (raw == null) return null;
    final u = raw.toUpperCase();
    for (final v in LeaveStatus.values) {
      if (v.apiCode == u || v.code == raw) return v;
    }
    return null;
  }
}

enum GatePassStatus {
  pendingExit('PENDING_EXIT', 'Pending exit'),
  released('STUDENT_RELEASED', 'Released'),
  returned('RETURNED', 'Returned'),
  none('NONE', 'None');

  const GatePassStatus(this.apiCode, this.label);
  final String apiCode;
  final String label;

  static GatePassStatus fromRaw(String? raw) {
    if (raw == null || raw.isEmpty) return GatePassStatus.none;
    final u = raw.toUpperCase();
    for (final v in GatePassStatus.values) {
      if (v.apiCode == u) return v;
    }
    return GatePassStatus.none;
  }
}
