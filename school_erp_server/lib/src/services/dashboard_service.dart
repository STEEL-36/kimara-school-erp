class DashboardService {
  Map<String, dynamic> adminOverview() {
    return {
      'attendanceRate': 94.2,
      'feeBalanceTzs': 42800000,
      'boardingOccupancy': 86,
      'medicalAlerts': 12,
      'gateClearanceAlerts': 5,
      'recentApprovals': 18,
      'transportOnRoute': 14,
      'pendingWorkflows': 23,
    };
  }

  Map<String, dynamic> parentOverview({required int childrenCount}) {
    return {
      'childrenCount': childrenCount,
      'attendanceThisWeek': 96.5,
      'feeBalanceTzs': childrenCount > 0 ? 850000 : 0,
      'pendingRequests': 2,
      'recentReportCards': 1,
      'upcomingExams': 3,
      'notificationsUnread': 4,
    };
  }

  Map<String, dynamic> teacherOverview() {
    return {
      'classesToday': 4,
      'attendancePending': 2,
      'workflowReviews': 5,
      'upcomingLessons': 6,
    };
  }

  Map<String, dynamic> healthOverview() {
    return {
      'clinicVisitsToday': 7,
      'medicationRequests': 3,
      'activeAlerts': 4,
      'workflowPending': 2,
    };
  }

  Map<String, dynamic> securityOverview() {
    return {
      'gatePassesToday': 42,
      'visitorsOnCampus': 6,
      'clearancePending': 5,
      'exitLogsToday': 38,
    };
  }

  /// Academic Master command centre — teaching & learning KPIs only.
  Map<String, dynamic> academicMasterOverview() {
    return {
      'academicOverview': {
        'totalStudents': 1248,
        'totalTeachers': 86,
        'totalSubjects': 24,
        'totalClasses': 42,
        'activeAcademicYear': '2025–2026',
        'currentTerm': 'Term II',
      },
      'examinationOverview': {
        'upcomingExams': 3,
        'ongoingExams': 1,
        'pendingMarksSubmission': 12,
        'pendingResultsApproval': 5,
      },
      'performanceAnalytics': {
        'schoolAverage': 62.4,
        'bestPerformingClass': 'Form 4 A',
        'worstPerformingClass': 'Form 1 C',
        'bestPerformingSubject': 'Mathematics',
        'worstPerformingSubject': 'Physics',
        'passRate': 78.5,
        'failureRate': 21.5,
      },
      'attendanceOverview': {
        'studentAttendancePercent': 94.2,
        'teacherAttendancePercent': 97.1,
        'chronicAbsenteeismAlerts': 8,
      },
      'notifications': [
        {'title': 'Timetable pending approval', 'type': 'TIMETABLE', 'priority': 'HIGH'},
        {'title': 'Form 3 Midterm marks awaiting approval', 'type': 'MARKS', 'priority': 'HIGH'},
        {'title': 'Promotion list — Form 2', 'type': 'PROMOTION', 'priority': 'MEDIUM'},
        {'title': 'Term II exam schedule published', 'type': 'ANNOUNCEMENT', 'priority': 'LOW'},
      ],
      'pendingApprovals': {
        'timetableApprovals': 2,
        'marksApprovals': 12,
        'promotionApprovals': 4,
      },
    };
  }
}
