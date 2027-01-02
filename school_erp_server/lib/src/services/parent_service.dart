import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/student_summary.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/services/academic_results_read_service.dart';
import 'package:school_erp_server/src/services/finance_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

/// Read-only parent portal — linked children only.
class ParentService {
  ParentService(this._students, this._finance, {AcademicResultsReadService? academics, CatalogStore? catalog, AttendanceRecordsRepository? attendanceRecords})
      : _academics = academics,
        _catalog = catalog,
        _attendanceRecords = attendanceRecords ?? NoOpAttendanceRecordsRepository();

  final StudentService _students;
  final FinanceService _finance;
  final AcademicResultsReadService? _academics;
  final CatalogStore? _catalog;
  final AttendanceRecordsRepository _attendanceRecords;

  static const _parentMessages = 'parent-portal-messages';

  Future<List<Map<String, dynamic>>> listChildren(String parentUserId, {required String schoolId}) async {
    final summaries = await _students.listStudentsForParent(parentUserId);
    final items = <Map<String, dynamic>>[];
    for (final s in summaries) {
      final reg = await _students.getStudent(s.id);
      if (reg != null && reg.schoolId == schoolId) {
        items.add(_childFromRegistration(reg));
      }
    }
    return items;
  }

  Future<Map<String, dynamic>> dashboardOverview(
    String parentUserId, {
    String? studentId,
    required String schoolId,
  }) async {
    final children = await listChildren(parentUserId, schoolId: schoolId);
    if (children.isEmpty) {
      return {'children': <Map<String, dynamic>>[], 'error': 'No linked students found for this account.'};
    }
    final selected = _resolveStudentId(children, studentId);
    await _assertLinked(parentUserId, selected, schoolId: schoolId);
    final detail = await _buildStudentDetail(parentUserId, selected, schoolId);
    return {
      'children': children,
      'selectedStudentId': selected,
      'guardianType': _guardianType(parentUserId),
      ...detail,
    };
  }

  Future<Map<String, dynamic>> childProfile(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final reg = await _students.getStudent(studentId);
    if (reg == null) throw StateError('Student not found');
    return {
      'profile': _profileFromRegistration(reg),
      'permissions': _permissions(),
    };
  }

  Future<Map<String, dynamic>> attendanceHistory(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final items = await _attendanceHistory(studentId);
    return {'items': items, 'summary': _attendanceSummaryFromItems(items)};
  }

  Future<Map<String, dynamic>> academics(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final reader = _academics;
    if (reader != null) {
      return reader.academicsForStudent(schoolId: schoolId, studentId: studentId);
    }
    return {
      'currentAverage': 0.0,
      'recentResults': <Map<String, dynamic>>[],
      'reportCards': <Map<String, dynamic>>[],
    };
  }

  Future<Map<String, dynamic>> exportReportCard(
    String parentUserId,
    String studentId, {
    required String schoolId,
    required String reportCardId,
    String format = 'pdf',
  }) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final reader = _academics;
    if (reader == null) throw StateError('Academic records unavailable');
    return reader.exportPublishedReportCard(
      schoolId: schoolId,
      studentId: studentId,
      reportCardId: reportCardId,
      format: format,
    );
  }

  Future<Map<String, dynamic>> fees(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final student = await _students.getStudent(studentId);
    final invoices = await _finance.listInvoices(parentUserId: parentUserId);
    final studentInvoices = invoices.where((i) => i.studentId == studentId).toList();
    final totalDue = studentInvoices.fold<double>(0, (s, i) => s + i.amountDue);
    final totalPaid = studentInvoices.fold<double>(0, (s, i) => s + i.amountPaid);
    final payments = await _paymentHistory(studentId);
    final ctrl = student?.bankControlNumber;
    return {
      'summary': {
        'totalFeesTzs': totalDue,
        'amountPaidTzs': totalPaid,
        'balanceTzs': totalDue - totalPaid,
        if (ctrl != null && ctrl.isNotEmpty) 'bankControlNumber': ctrl,
      },
      'invoices': studentInvoices.map((i) => {
            'id': i.id,
            'invoiceNo': i.invoiceNo,
            'amountDue': i.amountDue,
            'amountPaid': i.amountPaid,
            'balance': i.amountDue - i.amountPaid,
            'status': i.status,
            if (i.dueDate != null && i.dueDate!.isNotEmpty) 'dueDate': i.dueDate,
            if (i.feeCategory != null && i.feeCategory!.isNotEmpty) 'feeCategory': i.feeCategory,
            if (i.installmentLabel != null && i.installmentLabel!.isNotEmpty)
              'installmentLabel': i.installmentLabel,
            if ((i.bankControlNumber ?? ctrl) != null && (i.bankControlNumber ?? ctrl)!.isNotEmpty)
              'bankControlNumber': i.bankControlNumber ?? ctrl,
          }).toList(),
      'payments': payments,
    };
  }

  Future<Map<String, dynamic>> health(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    return _healthSummaryAsync(studentId);
  }

  Future<Map<String, dynamic>> discipline(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    return _disciplineSummaryAsync(studentId);
  }

  Future<Map<String, dynamic>> transport(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    return _transportInfoAsync(studentId);
  }

  Future<List<Map<String, dynamic>>> announcements(String parentUserId, {required String schoolId}) async {
    await listChildren(parentUserId, schoolId: schoolId);
    final reader = _academics;
    if (reader == null) return [];
    return reader.publishedAnnouncements(schoolId);
  }

  Future<List<Map<String, dynamic>>> messages(String parentUserId, {required String schoolId}) async {
    await listChildren(parentUserId, schoolId: schoolId);
    return _messagesFor(parentUserId);
  }

  Future<Map<String, dynamic>> sendMessage(
    String parentUserId,
    Map<String, dynamic> body, {
    required String schoolId,
  }) async {
    await listChildren(parentUserId, schoolId: schoolId);
    final recipient = body['recipient'] as String? ?? 'CLASS_TEACHER';
    final subject = body['subject'] as String? ?? '';
    final message = body['message'] as String? ?? '';
    if (message.trim().isEmpty) throw StateError('Message is required');
    final id = 'msg-${DateTime.now().millisecondsSinceEpoch}';
    final sentAt = DateTime.now().toUtc().toIso8601String();
    final record = {
      'id': id,
      'parentUserId': parentUserId,
      'studentId': body['studentId'],
      'recipient': recipient,
      'subject': subject,
      'message': message,
      'preview': message.length > 120 ? '${message.substring(0, 120)}…' : message,
      'status': 'SENT',
      'sentAt': sentAt,
      'isRead': false,
    };
    final catalog = _catalog;
    if (catalog != null) {
      await catalog.create(_parentMessages, record);
    }
    return record;
  }

  /// Delivers a staff-authored message to a parent inbox (parent portal catalog).
  Future<Map<String, dynamic>> deliverStaffMessage({
    required String parentUserId,
    required String schoolId,
    required String subject,
    required String message,
    required String senderId,
    required String senderRole,
    String? batchId,
  }) async {
    await listChildren(parentUserId, schoolId: schoolId);
    final id = batchId != null ? 'msg-$batchId-$parentUserId' : 'msg-${DateTime.now().millisecondsSinceEpoch}-$parentUserId';
    final sentAt = DateTime.now().toUtc().toIso8601String();
    final record = {
      'id': id,
      'parentUserId': parentUserId,
      'recipient': 'PARENT',
      'subject': subject,
      'message': message,
      'preview': message.length > 120 ? '${message.substring(0, 120)}…' : message,
      'status': 'SENT',
      'sentAt': sentAt,
      'isRead': false,
      'senderId': senderId,
      'senderRole': senderRole,
      'schoolId': schoolId,
      if (batchId != null) 'batchId': batchId,
    };
    final catalog = _catalog;
    if (catalog != null) {
      await catalog.create(_parentMessages, record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> events(String parentUserId, {required String schoolId}) async {
    await listChildren(parentUserId, schoolId: schoolId);
    final catalog = _catalog;
    if (catalog == null) return [];
    final rows = await catalog.list('school-events');
    return rows
        .map((r) => {...r.fields, 'id': r.id})
        .where((e) => (e['status'] as String? ?? 'PUBLISHED') != 'CANCELLED')
        .toList();
  }

  Future<Map<String, dynamic>> requestContactUpdate(
    String parentUserId,
    Map<String, dynamic> body, {
    required String schoolId,
  }) async {
    await listChildren(parentUserId, schoolId: schoolId);
    final record = {
      'id': 'cu-${DateTime.now().millisecondsSinceEpoch}',
      'parentUserId': parentUserId,
      'schoolId': schoolId,
      'status': 'PENDING_APPROVAL',
      'message': 'Contact update submitted for school review.',
      'fields': body,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    _ParentRequestStore.contactRequests.insert(0, record);
    final catalog = _catalog;
    if (catalog != null) {
      await catalog.create('parent-contact-requests', record);
    }
    return record;
  }

  Future<Map<String, dynamic>> requestMeeting(
    String parentUserId,
    Map<String, dynamic> body, {
    required String schoolId,
  }) async {
    final studentId = body['studentId'] as String? ?? '';
    if (studentId.isNotEmpty) {
      await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    } else {
      await listChildren(parentUserId, schoolId: schoolId);
    }
    final record = {
      'id': 'mtg-${DateTime.now().millisecondsSinceEpoch}',
      'parentUserId': parentUserId,
      'schoolId': schoolId,
      'studentId': studentId,
      'topic': body['topic'] as String? ?? 'General meeting',
      'preferredDate': body['preferredDate'] as String? ?? '',
      'notes': body['notes'] as String? ?? '',
      'status': 'PENDING',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
    _ParentRequestStore.meetingRequests.insert(0, record);
    final catalog = _catalog;
    if (catalog != null) {
      await catalog.create('parent-meeting-requests', record);
    }
    return record;
  }

  Future<List<Map<String, dynamic>>> listContactRequests(String parentUserId, {required String schoolId}) async {
    await listChildren(parentUserId, schoolId: schoolId);
    return _listStoredRequests(
      catalogKey: 'parent-contact-requests',
      memoryStore: _ParentRequestStore.contactRequests,
      parentUserId: parentUserId,
      schoolId: schoolId,
    );
  }

  Future<List<Map<String, dynamic>>> listMeetingRequests(String parentUserId, {required String schoolId}) async {
    await listChildren(parentUserId, schoolId: schoolId);
    return _listStoredRequests(
      catalogKey: 'parent-meeting-requests',
      memoryStore: _ParentRequestStore.meetingRequests,
      parentUserId: parentUserId,
      schoolId: schoolId,
    );
  }

  Future<List<Map<String, dynamic>>> _listStoredRequests({
    required String catalogKey,
    required List<Map<String, dynamic>> memoryStore,
    required String parentUserId,
    required String schoolId,
  }) async {
    final catalog = _catalog;
    if (catalog != null) {
      final rows = await catalog.list(catalogKey);
      final fromCatalog = rows
          .map((r) => {...r.fields, 'id': r.id})
          .where((r) => r['parentUserId'] == parentUserId && r['schoolId'] == schoolId)
          .toList();
      if (fromCatalog.isNotEmpty) return fromCatalog;
    }
    return memoryStore.where((r) => r['parentUserId'] == parentUserId && r['schoolId'] == schoolId).toList();
  }

  Future<Map<String, dynamic>> homework(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final reg = await _students.getStudent(studentId);
    if (reg == null) return {'items': <Map<String, dynamic>>[]};
    final catalog = _catalog;
    if (catalog == null) return {'items': <Map<String, dynamic>>[]};
    final rows = await catalog.list('subject-teacher-assessments');
    final items = rows
        .where((r) =>
            r.fields['className'] == reg.className &&
            (r.fields['streamName'] as String? ?? '') == reg.streamName &&
            (r.fields['type'] as String? ?? 'HOMEWORK') == 'HOMEWORK')
        .map((r) => {...r.fields, 'id': r.id})
        .toList();
    return {'items': items};
  }

  Future<Map<String, dynamic>> boarding(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final reg = await _students.getStudent(studentId);
    if (reg == null) return {'boarding': false};
    return {
      'boarding': reg.studentType == 'BOARDING' || reg.boardingStatus == 'BOARDING',
      'dormitory': reg.assignedDormitory,
      'room': reg.assignedRoom,
      'bed': reg.assignedBed,
      'boardingStatus': reg.boardingStatus,
      'approvalStatus': reg.boardingApprovalStatus,
    };
  }

  Future<Map<String, dynamic>> childTimetable(String parentUserId, String studentId, {required String schoolId}) async {
    await _assertLinked(parentUserId, studentId, schoolId: schoolId);
    final reg = await _students.getStudent(studentId);
    if (reg == null) return {'className': '', 'streamName': ''};
    return {
      'className': reg.className,
      'streamName': reg.streamName,
      'classId': 'cls-${reg.className.toLowerCase().replaceAll(' ', '-')}',
      'streamId': 'stream-${reg.streamName.toLowerCase()}',
      'academicUnit': reg.academicUnit,
      'division': reg.division,
    };
  }

  Future<Map<String, dynamic>> legacyOverview(String parentUserId, {required String schoolId}) async {
    final dash = await dashboardOverview(parentUserId, schoolId: schoolId);
    if (dash['error'] != null) return dash;
    final quick = dash['quickSummary'] as Map<String, dynamic>? ?? {};
    final recentResults = dash['recentResults'] as List? ?? [];
    return {
      'childrenCount': (dash['children'] as List?)?.length ?? 0,
      'attendanceThisWeek': quick['attendancePercent'] ?? 0,
      'feeBalanceTzs': quick['feeBalanceTzs'] ?? 0,
      'pendingRequests': 0,
      'recentReportCards': (dash['reportCards'] as List?)?.length ?? 0,
      'upcomingExams': recentResults.length,
      'notificationsUnread': (dash['messages'] as List?)?.where((m) => m is Map && m['isRead'] != true).length ?? 0,
    };
  }

  String _resolveStudentId(List<Map<String, dynamic>> children, String? studentId) {
    if (studentId != null && children.any((c) => c['id'] == studentId)) return studentId;
    return children.first['id'] as String;
  }

  Future<void> _assertLinked(String parentUserId, String studentId, {required String schoolId}) async {
    final children = await _students.listStudentsForParent(parentUserId);
    if (!children.any((c) => c.id == studentId)) {
      throw TenantAccessDenied('You are not linked to this student');
    }
    final reg = await _students.getStudent(studentId);
    if (reg == null || reg.schoolId != schoolId) {
      throw TenantAccessDenied('Student is not in the active school context');
    }
  }

  Map<String, dynamic> _childFromSummary(StudentSummary s) => {
        'id': s.id,
        'fullName': s.fullName,
        'admissionNumber': s.admissionNo,
        'className': s.className,
        'streamName': s.streamName,
        'classLabel': '${s.className} ${s.streamName}'.trim(),
        'hostelStatus': s.studentType == 'BOARDING' ? 'Boarding' : 'Day',
        'studentType': s.studentType,
        'photoUrl': null,
      };

  Map<String, dynamic> _childFromRegistration(StudentRegistration reg) => {
        ..._childFromSummary(reg.toSummary()),
        'academicUnit': reg.academicUnit,
        'division': reg.division,
        'boardingStatus': reg.boardingStatus,
      };

  Future<Map<String, dynamic>> _buildStudentDetail(
    String parentUserId,
    String studentId,
    String schoolId,
  ) async {
    final reg = await _students.getStudent(studentId);
    final academicsData = await academics(parentUserId, studentId, schoolId: schoolId);
    final attendanceItems = await _attendanceHistory(studentId);
    final attendanceSummary = _attendanceSummaryFromItems(attendanceItems);
    final feesData = await fees(parentUserId, studentId, schoolId: schoolId);
    final feeSummary = feesData['summary'] as Map<String, dynamic>? ?? {};
    final disciplineData = await _disciplineSummaryAsync(studentId);
    final healthData = await _healthSummaryAsync(studentId);
    final transportData = await _transportInfoAsync(studentId);
    final announcementItems = await announcements(parentUserId, schoolId: schoolId);
    final messageItems = await _messagesFor(parentUserId);
    final eventItems = await events(parentUserId, schoolId: schoolId);

    return {
      'childOverview': reg != null ? _profileFromRegistration(reg) : <String, dynamic>{},
      'quickSummary': {
        'attendancePercent': attendanceSummary['attendancePercent'] ?? 0,
        'averageScore': academicsData['currentAverage'] ?? academicsData['averageScore'] ?? 0,
        'feeBalanceTzs': feeSummary['balanceTzs'] ?? 0,
        'activeDisciplineCases': disciplineData['activeCases'] ?? 0,
      },
      'recentResults': academicsData['recentResults'] ?? <Map<String, dynamic>>[],
      'reportCards': academicsData['reportCards'] ?? <Map<String, dynamic>>[],
      'attendanceSummary': attendanceSummary,
      'feeSummary': feeSummary,
      'announcements': announcementItems,
      'messages': messageItems,
      'upcomingEvents': eventItems,
      'healthSummary': healthData,
      'disciplineSummary': disciplineData,
      'transport': transportData,
      'permissions': _permissions(),
      'smsNotifications': _smsSettings,
    };
  }

  Map<String, dynamic> _profileFromRegistration(StudentRegistration reg) => {
        'id': reg.id,
        'fullName': '${reg.firstName} ${reg.lastName}'.trim(),
        'admissionNumber': reg.admissionNo,
        'className': reg.className,
        'streamName': reg.streamName,
        'academicUnit': reg.academicUnit,
        'division': reg.division,
        'boardingStatus': reg.boardingStatus,
        'hostelStatus': reg.studentType == 'BOARDING' ? 'Boarding' : 'Day',
        'gender': reg.gender,
        'dateOfBirth': reg.dateOfBirth,
        'studentStatus': reg.studentStatus,
        'assignedDormitory': reg.assignedDormitory,
        'assignedRoom': reg.assignedRoom,
      };

  String _guardianType(String parentUserId) => 'GUARDIAN';

  Map<String, dynamic> _attendanceSummaryFromItems(List<Map<String, dynamic>> items) {
    var present = 0;
    var absent = 0;
    var late = 0;
    for (final item in items) {
      switch ((item['status'] as String? ?? '').toUpperCase()) {
        case 'PRESENT':
          present++;
        case 'ABSENT':
          absent++;
        case 'LATE':
          late++;
      }
    }
    final total = present + absent + late;
    return {
      'presentDays': present,
      'absentDays': absent,
      'lateArrivals': late,
      'attendancePercent': total == 0 ? 0 : ((present / total) * 100).round(),
    };
  }

  Future<List<Map<String, dynamic>>> _attendanceHistory(String studentId) async {
    return _attendanceRecords.listForStudent(studentId);
  }

  Future<List<Map<String, dynamic>>> _paymentHistory(String studentId) =>
      _finance.listPaymentsForStudent(studentId);

  Future<Map<String, dynamic>> _healthSummaryAsync(String studentId) async {
    final catalog = _catalog;
    if (catalog == null) {
      return {
        'clinicVisits': 0,
        'medicalAlerts': 0,
        'medicationNotifications': 0,
        'items': <Map<String, dynamic>>[],
      };
    }
    final visits = (await catalog.list('clinic-visits'))
        .where((r) => r.fields['studentId'] == studentId)
        .map((r) => {...r.fields, 'id': r.id})
        .toList();
    final profiles = (await catalog.list('medical-records'))
        .where((r) => r.fields['studentId'] == studentId)
        .toList();
    var alerts = 0;
    for (final p in profiles) {
      final conditions = p.fields['conditions'] as List? ?? [];
      alerts += conditions.length;
    }
    final meds = (await catalog.list('health-medication-admin'))
        .where((r) => r.fields['studentId'] == studentId)
        .toList();
    return {
      'clinicVisits': visits.length,
      'medicalAlerts': alerts,
      'medicationNotifications': meds.length,
      'items': visits,
    };
  }

  Future<Map<String, dynamic>> _disciplineSummaryAsync(String studentId) async {
    final catalog = _catalog;
    if (catalog == null) {
      return {'warnings': 0, 'activeCases': 0, 'suspensions': 0, 'items': <Map<String, dynamic>>[]};
    }
    final ctItems = (await catalog.list('class-teacher-discipline'))
        .where((r) => r.fields['studentId'] == studentId)
        .map((r) => {...r.fields, 'id': r.id, 'source': 'CLASS_TEACHER'})
        .toList();
    final officerCases = (await catalog.list('discipline-cases'))
        .where((r) => r.fields['studentId'] == studentId)
        .map((r) => {...r.fields, 'id': r.id, 'source': 'DISCIPLINE_OFFICER'})
        .toList();
    final warnings = (await catalog.list('discipline-warnings'))
        .where((r) => r.fields['studentId'] == studentId)
        .toList();
    final items = [...ctItems, ...officerCases];
    final active = items.where((i) => (i['status'] as String? ?? '').toUpperCase() == 'OPEN').length;
    final suspensions = items.where((i) => (i['severity'] as String? ?? '').toUpperCase() == 'SUSPENSION').length;
    return {
      'warnings': warnings.length,
      'activeCases': active,
      'suspensions': suspensions,
      'items': items,
    };
  }

  Future<Map<String, dynamic>> _transportInfoAsync(String studentId) async {
    final reg = await _students.getStudent(studentId);
    if (reg == null) return {'usesTransport': false};
    final uses = reg.transportRequired || (reg.assignedTransportRoute?.isNotEmpty ?? false);
    return {
      'usesTransport': uses,
      'route': reg.assignedTransportRoute ?? reg.route,
      'pickupPoint': reg.assignedTransportPickupPoint ?? reg.pickupPoint,
      'vehicle': reg.assignedTransportVehicle,
      'driver': reg.assignedTransportDriver,
      'approvalStatus': reg.transportApprovalStatus,
    };
  }

  Future<List<Map<String, dynamic>>> _messagesFor(String parentUserId) async {
    final catalog = _catalog;
    if (catalog == null) return [];
    final rows = await catalog.list(_parentMessages);
    return rows
        .where((r) => r.fields['parentUserId'] == parentUserId)
        .map((r) => {...r.fields, 'id': r.id})
        .toList()
      ..sort((a, b) => (b['sentAt'] as String? ?? '').compareTo(a['sentAt'] as String? ?? ''));
  }

  Map<String, dynamic> _permissions() => {
        'canView': [
          'Student profile',
          'Attendance',
          'Results & report cards',
          'Fees & statements',
          'Health summary',
          'Discipline records',
          'Announcements',
          'Timetables',
        ],
        'canDo': [
          'Send messages',
          'Request student leave',
          'Download reports',
          'Download fee statements',
          'Request meetings',
          'Update contact information (subject to approval)',
        ],
        'cannotDo': [
          'Edit academic records',
          'Edit attendance',
          'Edit fees',
          'Edit discipline records',
          'Access other students',
        ],
      };

  static const _smsSettings = {
    'enabled': true,
    'channels': ['SMS', 'IN_APP'],
    'types': ['Absence from school', 'Examination results', 'Fee reminders', 'Discipline incidents', 'Emergency alerts'],
  };
}

class _ParentRequestStore {
  static final contactRequests = <Map<String, dynamic>>[];
  static final meetingRequests = <Map<String, dynamic>>[];
}
