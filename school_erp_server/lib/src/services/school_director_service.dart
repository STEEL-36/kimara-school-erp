import 'package:school_erp_server/src/models/school_director.dart';
import 'package:school_erp_server/src/models/school_tenant.dart';
import 'package:school_erp_server/src/repositories/school_director_repository.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/school_analytics_service.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';

class SchoolDirectorService {
  SchoolDirectorService(this._repo, {ExportService? exportService, this.schoolSetupService, SchoolAnalyticsService? analytics})
      : _exportService = exportService ?? ExportService(),
        _analytics = analytics;

  final SchoolDirectorRepository _repo;
  final ExportService _exportService;
  final SchoolSetupService? schoolSetupService;
  SchoolAnalyticsService? _analytics;
  SchoolBrandingService? _brandingService;

  void bindAnalytics(SchoolAnalyticsService analytics) => _analytics = analytics;

  void bindBranding(SchoolBrandingService branding) => _brandingService = branding;

  String _resolveSchoolId(String? schoolId) =>
      (schoolId == null || schoolId.isEmpty) ? 'sch-1' : schoolId;

  /// Live KPIs from analytics when bound; otherwise in-memory director metrics.
  Future<Map<String, dynamic>> _schoolMetrics(String schoolId) async {
    final analytics = _analytics;
    if (analytics != null) {
      final dash = await analytics.directorDashboardPayload(schoolId);
      final exec = dash['executiveSummary'] as Map<String, dynamic>? ?? {};
      final finance = exec['finance'] as Map<String, dynamic>? ?? {};
      final academics = exec['academics'] as Map<String, dynamic>? ?? {};
      final students = exec['students'] as Map<String, dynamic>? ?? {};
      final staff = exec['staff'] as Map<String, dynamic>? ?? {};
      final operations = exec['operations'] as Map<String, dynamic>? ?? {};
      return {
        'feeCollectionPercent': finance['feeCollectionPercent'] ?? 0,
        'academics': academics,
        'finance': finance,
        'students': students,
        'staff': staff,
        'operations': operations,
        'enrollmentCapacity': students['totalStudents'] ?? 0,
      };
    }
    if (_repo is InMemorySchoolDirectorRepository) {
      return _repo.metricsForSchool(schoolId);
    }
    return {};
  }

  Future<List<SchoolTenant>> listSchools() async {
    final setup = schoolSetupService;
    if (setup != null) {
      final schools = await setup.listSchools(activeOnly: true);
      return schools
          .map(
            (s) => SchoolTenant(
              id: s.id,
              name: s.name,
              location: s.locationLabel,
              level: s.structureType.label,
              isActive: s.isActive,
            ),
          )
          .toList();
    }
    return _repo.listSchools();
  }

  Future<Map<String, dynamic>> dashboardOverview({String? schoolId}) async {
    final sid = _resolveSchoolId(schoolId);
    if (_analytics != null) {
      final live = await _analytics!.directorDashboardPayload(sid);
      final approvals = await _repo.listApprovals(schoolId: sid);
      final risks = await _repo.listRisks(schoolId: sid);
      final pendingApprovals = approvals.where((a) => a.status == 'PENDING' || a.status == 'PENDING_BOARD').length;
      final exec = live['executiveSummary'] as Map<String, dynamic>? ?? {};
      final finance = exec['finance'] as Map<String, dynamic>? ?? {};
      final feePct = finance['feeCollectionPercent'] as num? ?? 0;
      final operations = exec['operations'] as Map<String, dynamic>? ?? {};
      final alerts = <Map<String, dynamic>>[];
      if (pendingApprovals > 0) {
        alerts.add({'title': '$pendingApprovals executive approval(s) pending', 'type': 'APPROVAL', 'priority': 'HIGH'});
      }
      if (risks.any((r) => r.severity == 'HIGH' && r.status == 'OPEN')) {
        alerts.add({'title': 'High-severity risk(s) require attention', 'type': 'RISK', 'priority': 'HIGH'});
      }
      if (feePct < 92) {
        alerts.add({'title': 'Fee collection at $feePct% — below 92% target', 'type': 'FINANCE', 'priority': 'MEDIUM'});
      }
      if ((operations['medicalAlerts'] as num? ?? 0) > 0) {
        alerts.add({'title': '${operations['medicalAlerts']} medical alert(s)', 'type': 'HEALTH', 'priority': 'HIGH'});
      }
      final schools = await listSchools();
      SchoolTenant school;
      try {
        school = schools.firstWhere((s) => s.id == sid);
      } catch (_) {
        school = const SchoolTenant(id: 'sch-1', name: 'School', location: '', level: '', isActive: true);
      }
      return {
        ...live,
        'schoolName': school.name,
        'pendingApprovals': pendingApprovals,
        'alerts': alerts,
        'notifications': alerts,
        'departmentHeads': _departmentHeads(),
      };
    }

    final metrics = await _schoolMetrics(sid);

    final approvals = await _repo.listApprovals(schoolId: sid);
    final risks = await _repo.listRisks(schoolId: sid);
    final pendingApprovals = approvals.where((a) => a.status == 'PENDING' || a.status == 'PENDING_BOARD').length;
    final feePct = metrics['feeCollectionPercent'] as num? ?? 88.4;
    final securityIncidents = (metrics['operations'] as Map?)?['securityIncidents'] ?? 0;

    final alerts = <Map<String, dynamic>>[];
    if (pendingApprovals > 0) {
      alerts.add({'title': '$pendingApprovals executive approval(s) pending', 'type': 'APPROVAL', 'priority': 'HIGH'});
    }
    if (risks.any((r) => r.severity == 'HIGH' && r.status == 'OPEN')) {
      alerts.add({'title': 'High-severity risk(s) require attention', 'type': 'RISK', 'priority': 'HIGH'});
    }
    if (feePct < 92) {
      alerts.add({'title': 'Fee collection at $feePct% — below 92% target', 'type': 'FINANCE', 'priority': 'MEDIUM'});
    }
    if (securityIncidents is num && securityIncidents > 0) {
      alerts.add({'title': '$securityIncidents security incident(s) active', 'type': 'SECURITY', 'priority': 'HIGH'});
    }
    if (await _repo.listCompliance(schoolId: sid).then((c) => c.any((x) => x.status == 'EXPIRING_SOON'))) {
      alerts.add({'title': 'Compliance certificate expiring soon', 'type': 'COMPLIANCE', 'priority': 'MEDIUM'});
    }

    final school = (await _repo.listSchools()).firstWhere((s) => s.id == sid, orElse: () => const SchoolTenant(id: 'sch-1', name: 'School', location: '', level: '', isActive: true));

    return {
      'schoolId': sid,
      'schoolName': school.name,
      'executiveSummary': {
        'students': metrics['students'] ?? {},
        'staff': metrics['staff'] ?? {},
        'academics': metrics['academics'] ?? {},
        'finance': metrics['finance'] ?? {},
        'operations': metrics['operations'] ?? {},
      },
      'mobileSummary': {
        'schoolPerformance': '${(metrics['academics'] as Map?)?['passRate'] ?? '—'}% pass rate',
        'feeCollectionStatus': '$feePct% collected',
        'studentEnrollment': '${(metrics['students'] as Map?)?['totalStudents'] ?? '—'} enrolled',
        'staffAttendance': '${(metrics['staff'] as Map?)?['staffAttendancePercent'] ?? '—'}%',
        'securityAlerts': securityIncidents,
        'emergencyNotifications': alerts.where((a) => a['priority'] == 'HIGH').length,
        'keyFinancialIndicator': '${(metrics['finance'] as Map?)?['profitLossTzs'] ?? 0} TZS profit/loss',
      },
      'pendingApprovals': pendingApprovals,
      'alerts': alerts,
      'notifications': alerts,
      'departmentHeads': _departmentHeads(),
    };
  }

  List<Map<String, dynamic>> _departmentHeads() => [
        {'role': 'Academic Master', 'name': 'Academic Master', 'route': '/academics', 'status': 'OK'},
        {'role': 'Head of Security', 'name': 'Chief Security Officer', 'route': '/head-security', 'status': 'ALERT'},
        {'role': 'Head Matron', 'name': 'Head Matron / Patron', 'route': '/head-boarding', 'status': 'OK'},
        {'role': 'Head Driver', 'name': 'Head Driver', 'route': '/head-driver', 'status': 'OK'},
        {'role': 'Head Chef', 'name': 'Head Chef', 'route': '/head-chef', 'status': 'OK'},
        {'role': 'School Doctor', 'name': 'Dr. Sarah Kimaro', 'route': '/school-doctor', 'status': 'OK'},
        {'role': 'School Secretary', 'name': 'Mary Joseph', 'route': '/school-secretary', 'status': 'OK'},
      ];

  Future<Map<String, dynamic>> analytics({String? schoolId}) async {
    final sid = _resolveSchoolId(schoolId);
    if (_analytics != null) {
      final dash = await _analytics!.directorDashboardPayload(sid);
      final exec = dash['executiveSummary'] as Map<String, dynamic>? ?? {};
      final academics = exec['academics'] as Map<String, dynamic>? ?? {};
      final finance = exec['finance'] as Map<String, dynamic>? ?? {};
      final staff = exec['staff'] as Map<String, dynamic>? ?? {};
      final feePct = finance['feeCollectionPercent'] as num? ?? 0;
      return {
        'schoolId': sid,
        'academicAnalytics': {
          'schoolPerformanceTrend': [58.2, 59.8, 61.1, academics['schoolAverage'] ?? 62.4],
          'subjectPerformance': [
            {'subject': 'Mathematics', 'average': 68.2},
            {'subject': 'English', 'average': 64.5},
            {'subject': 'Physics', 'average': 52.1},
          ],
          'teacherPerformance': {'topPerformer': 'Staff', 'avgClassScore': academics['schoolAverage'] ?? 65.3},
          'nationalExamComparison': 'Form 4: ${academics['passRate'] ?? 0}% pass rate (live)',
        },
        'financialAnalytics': {
          'incomeStatement': {
            'revenue': finance['collectedTzs'] ?? 0,
            'expenses': finance['outstandingTzs'] ?? 0,
            'net': finance['profitLossTzs'] ?? 0,
          },
          'cashFlow': {'inflow': finance['collectedTzs'] ?? 0, 'outflow': finance['outstandingTzs'] ?? 0},
          'budgetPerformance': feePct,
          'feeCollectionTrend': [82, 84, 86, feePct],
        },
        'hrAnalytics': {
          'staffAttendance': staff['staffAttendancePercent'] ?? 97.1,
          'staffTurnover': 4.2,
          'leaveStatistics': {'onLeave': 0, 'pendingLeave': staff['pendingLeaveRequests'] ?? 0},
          'departmentPerformance': [
            {'department': 'Academics', 'score': 92},
            {'department': 'Finance', 'score': 88},
            {'department': 'Operations', 'score': 85},
          ],
        },
      };
    }
    final metrics = await _schoolMetrics(sid);
    final academics = metrics['academics'] as Map<String, dynamic>? ?? {};
    final finance = metrics['finance'] as Map<String, dynamic>? ?? {};
    final staff = metrics['staff'] as Map<String, dynamic>? ?? {};
    final feePct = metrics['feeCollectionPercent'] as num? ?? 88.4;

    return {
      'schoolId': sid,
      'academicAnalytics': {
        'schoolPerformanceTrend': [58.2, 59.8, 61.1, academics['schoolAverage'] ?? 62.4],
        'subjectPerformance': [
          {'subject': 'Mathematics', 'average': 68.2},
          {'subject': 'English', 'average': 64.5},
          {'subject': 'Physics', 'average': 52.1},
        ],
        'teacherPerformance': {'topPerformer': 'Mr. Joseph Kimaro', 'avgClassScore': 65.3},
        'nationalExamComparison': 'Form 4: ${academics['passRate'] ?? 78.5}% pass vs 74% national',
      },
      'financialAnalytics': {
        'incomeStatement': {
          'revenue': finance['totalRevenueTzs'] ?? 0,
          'expenses': finance['expensesTzs'] ?? 0,
          'net': (finance['totalRevenueTzs'] as num? ?? 0) - (finance['expensesTzs'] as num? ?? 0),
        },
        'cashFlow': {'inflow': finance['feesCollectedTzs'] ?? 0, 'outflow': finance['expensesTzs'] ?? 0},
        'budgetPerformance': feePct,
        'feeCollectionTrend': [82, 84, 86, feePct],
      },
      'hrAnalytics': {
        'staffAttendance': staff['staffAttendancePercent'] ?? 97.1,
        'staffTurnover': 4.2,
        'leaveStatistics': {'onLeave': 3, 'pendingLeave': 5},
        'departmentPerformance': [
          {'department': 'Academics', 'score': 92},
          {'department': 'Finance', 'score': 88},
          {'department': 'Operations', 'score': 85},
        ],
      },
    };
  }

  Future<Map<String, dynamic>> departmentMonitoring({String? schoolId}) async => {
        'schoolId': _resolveSchoolId(schoolId),
        'departments': [
          {'name': 'Academics', 'route': '/academics', 'highlights': ['Pass rate 78.5%', '12 marks pending approval'], 'status': 'OK'},
          {'name': 'Finance', 'route': '/finance', 'highlights': ['42.8M outstanding', '88.4% collection'], 'status': 'WATCH'},
          {'name': 'Transport', 'route': '/head-driver', 'highlights': ['14 vehicles active', 'All routes on schedule'], 'status': 'OK'},
          {'name': 'Security', 'route': '/head-security', 'highlights': ['2 active incidents', '4 guards on duty'], 'status': 'ALERT'},
          {'name': 'Hostel', 'route': '/head-boarding', 'highlights': ['86% occupancy', '3 pending admissions'], 'status': 'OK'},
          {'name': 'Medical', 'route': '/school-doctor', 'highlights': ['7 clinic visits today', '0 emergencies'], 'status': 'OK'},
          {'name': 'Kitchen', 'route': '/head-chef', 'highlights': ['Meal service on time', 'Inventory OK'], 'status': 'OK'},
          {'name': 'Discipline', 'route': '/discipline-officer', 'highlights': ['2 open cases', '1 investigation'], 'status': 'OK'},
        ],
      };

  Future<List<ExecutiveApproval>> listApprovals({String? schoolId}) =>
      _repo.listApprovals(schoolId: _resolveSchoolId(schoolId));

  Future<ExecutiveApproval> decideApproval(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final decision = (body['decision'] as String? ?? 'APPROVED').toUpperCase();
    final stage = (body['stage'] as String? ?? 'director').toLowerCase();
    final items = await _repo.listApprovals();
    final current = items.firstWhere((a) => a.id == id, orElse: () => throw StateError('Approval not found'));

    if (decision == 'REJECTED') {
      return _repo.saveApproval(current.copyWith(
        status: 'REJECTED',
        directorDecision: stage == 'director' ? 'REJECTED' : current.directorDecision,
        boardDecision: stage == 'board' ? 'REJECTED' : current.boardDecision,
      ));
    }

    if (stage == 'board' || current.status == 'PENDING_BOARD') {
      if (current.status != 'PENDING_BOARD') throw StateError('Board approval not required yet');
      return _repo.saveApproval(current.copyWith(status: 'APPROVED', boardDecision: 'APPROVED'));
    }

    if (current.requiresDualApproval) {
      return _repo.saveApproval(current.copyWith(status: 'PENDING_BOARD', directorDecision: 'APPROVED'));
    }

    return _repo.saveApproval(current.copyWith(status: 'APPROVED', directorDecision: 'APPROVED'));
  }

  Future<List<StrategicGoal>> listGoals({String? schoolId}) =>
      _repo.listGoals(schoolId: _resolveSchoolId(schoolId));

  Future<StrategicGoal> createGoal(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sg-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveGoal(StrategicGoal.fromJson({...body, 'id': id}));
  }

  Future<List<RiskItem>> listRisks({String? schoolId}) => _repo.listRisks(schoolId: _resolveSchoolId(schoolId));
  Future<List<ComplianceRecord>> listCompliance({String? schoolId}) =>
      _repo.listCompliance(schoolId: _resolveSchoolId(schoolId));
  Future<List<AuditLogEntry>> listAuditLogs({String? schoolId}) =>
      _repo.listAuditLogs(schoolId: _resolveSchoolId(schoolId));

  Future<Map<String, dynamic>> admissionsOversight({String? schoolId}) async {
    final sid = _resolveSchoolId(schoolId);
    final metrics = await _schoolMetrics(sid);
    final students = metrics['students'] as Map<String, dynamic>? ?? {};
    return {
      'schoolId': sid,
      'applicationsPending': sid == 'sch-2' ? 1 : 2,
      'enrollmentCapacity': metrics['enrollmentCapacity'] ?? 1350,
      'currentEnrollment': students['totalStudents'] ?? 1248,
      'retentionRate': 96.8,
      'applications': [
        {'applicantName': 'James Mwangi', 'classApplied': 'Form 1', 'status': 'PENDING', 'documentsStatus': 'INCOMPLETE'},
        {'applicantName': 'Fatima Said', 'classApplied': 'Form 2', 'status': 'UNDER_REVIEW', 'documentsStatus': 'COMPLETE'},
      ],
    };
  }

  Future<Map<String, dynamic>> reports({String? schoolId}) async {
    final sid = _resolveSchoolId(schoolId);
    final metrics = await _schoolMetrics(sid);
    final academics = metrics['academics'] as Map<String, dynamic>? ?? {};
    final finance = metrics['finance'] as Map<String, dynamic>? ?? {};
    final students = metrics['students'] as Map<String, dynamic>? ?? {};
    final staff = metrics['staff'] as Map<String, dynamic>? ?? {};
    final operations = metrics['operations'] as Map<String, dynamic>? ?? {};
    final approvals = await _repo.listApprovals(schoolId: sid);

    return {
      'schoolId': sid,
      'executiveReports': {
        'academicPerformance': {
          'passRate': academics['passRate'],
          'schoolAverage': academics['schoolAverage'],
          'ranking': 'District #3',
        },
        'financialReport': {
          'revenue': finance['totalRevenueTzs'],
          'expenses': finance['expensesTzs'],
          'profit': finance['profitLossTzs'],
        },
        'enrollmentReport': {'total': students['totalStudents'], 'boarding': students['boardingStudents'], 'day': students['dayScholars']},
        'staffReport': {'total': staff['totalEmployees'], 'attendance': staff['staffAttendancePercent']},
        'infrastructureReport': {'activeProjects': 1, 'completedThisYear': 2},
      },
      'operationalReports': {
        'transport': {'activeVehicles': operations['vehiclesActive'], 'tripsToday': 28},
        'hostel': {'occupancy': operations['hostelOccupancyPercent'], 'disciplineCases': 2},
        'security': {'incidents': operations['securityIncidents'], 'visitorsToday': 6},
        'medical': {'visitsToday': operations['clinicVisitsToday'], 'referrals': 1},
      },
      'approvalSummary': {
        'pending': approvals.where((a) => a.status == 'PENDING' || a.status == 'PENDING_BOARD').length,
        'approvedThisMonth': 24,
      },
      'exportFormats': ['PDF', 'Excel', 'PowerPoint'],
      'exportTypes': ['academic', 'financial', 'enrollment', 'staff', 'operational', 'executive'],
    };
  }

  Future<Map<String, dynamic>> exportReport({
    required String reportType,
    required String format,
    String? schoolId,
  }) async {
    final data = await reports(schoolId: schoolId);
    final sid = data['schoolId'] as String? ?? 'sch-1';
    final school = (await _repo.listSchools()).firstWhere((s) => s.id == sid, orElse: () => SchoolTenant(id: sid, name: 'School', location: '', level: '', isActive: true));

    final rows = <Map<String, dynamic>>[];
    switch (reportType.toLowerCase()) {
      case 'academic':
        final a = data['executiveReports']['academicPerformance'] as Map<String, dynamic>;
        rows.addAll([
          {'metric': 'Pass rate', 'value': '${a['passRate']}%'},
          {'metric': 'School average', 'value': '${a['schoolAverage']}'},
          {'metric': 'Ranking', 'value': a['ranking']},
        ]);
      case 'financial':
        final f = data['executiveReports']['financialReport'] as Map<String, dynamic>;
        rows.addAll([
          {'metric': 'Revenue', 'value': '${f['revenue']} TZS'},
          {'metric': 'Expenses', 'value': '${f['expenses']} TZS'},
          {'metric': 'Profit', 'value': '${f['profit']} TZS'},
        ]);
      case 'enrollment':
        final e = data['executiveReports']['enrollmentReport'] as Map<String, dynamic>;
        rows.addAll([
          {'metric': 'Total', 'value': '${e['total']}'},
          {'metric': 'Boarding', 'value': '${e['boarding']}'},
          {'metric': 'Day scholars', 'value': '${e['day']}'},
        ]);
      case 'staff':
        final s = data['executiveReports']['staffReport'] as Map<String, dynamic>;
        rows.addAll([
          {'metric': 'Total staff', 'value': '${s['total']}'},
          {'metric': 'Attendance', 'value': '${s['attendance']}%'},
        ]);
      case 'operational':
        final o = data['operationalReports'] as Map<String, dynamic>;
        for (final entry in o.entries) {
          final m = entry.value as Map<String, dynamic>;
          for (final kv in m.entries) {
            rows.add({'metric': '${entry.key}.${kv.key}', 'value': '${kv.value}'});
          }
        }
      default:
        rows.add({'metric': 'School', 'value': school.name});
        rows.add({'metric': 'Report type', 'value': reportType});
        rows.add({'metric': 'Generated', 'value': DateTime.now().toIso8601String()});
    }

    return _exportService.executiveReport(
      title: '${school.name} — ${reportType.toUpperCase()} Report',
      rows: rows,
      format: format,
      letterhead: _brandingService != null
          ? (await _brandingService!.buildDocumentExportContext(sid)).letterhead
          : null,
    );
  }

  Future<List<Map<String, dynamic>>> searchExecutiveContent(String query, {String? schoolId}) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final sid = _resolveSchoolId(schoolId);
    final results = <Map<String, dynamic>>[];

    for (final a in await _repo.listApprovals(schoolId: sid)) {
      final haystack = '${a.title} ${a.description} ${a.category} ${a.requestedBy}'.toLowerCase();
      if (haystack.contains(q)) {
        results.add({
          'type': 'approval',
          'title': a.title,
          'subtitle': '${a.category} · ${a.status}',
          'route': '/school-director/approvals',
        });
      }
    }
    for (final g in await _repo.listGoals(schoolId: sid)) {
      final haystack = '${g.goalTitle} ${g.category}'.toLowerCase();
      if (haystack.contains(q)) {
        results.add({
          'type': 'goal',
          'title': g.goalTitle,
          'subtitle': 'Strategic goal · ${g.status}',
          'route': '/school-director/strategic-planning',
        });
      }
    }
    for (final r in await _repo.listRisks(schoolId: sid)) {
      final haystack = '${r.title} ${r.riskCategory}'.toLowerCase();
      if (haystack.contains(q)) {
        results.add({
          'type': 'risk',
          'title': r.title,
          'subtitle': 'Risk · ${r.severity}',
          'route': '/school-director/risk-compliance',
        });
      }
    }
    return results;
  }

  Future<Map<String, dynamic>> sendCommunication(Map<String, dynamic> body) async => {
        'status': 'SENT',
        'channel': body['channel'] ?? 'EMAIL',
        'recipient': body['recipient'] ?? 'ALL_STAFF',
        'subject': body['subject'] ?? '',
        'sentDate': DateTime.now().toIso8601String(),
      };
}
