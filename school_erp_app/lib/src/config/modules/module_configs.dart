import 'package:school_erp_app/src/config/modules/module_tab_config.dart';

abstract final class ModuleConfigs {
  static const academics = ModuleHubConfig(
    eyebrow: 'Academic',
    title: 'Academics',
    subtitle: 'Classes, subjects, timetables, attendance, and examinations',
    summaryEndpoint: '/api/v1/academics/summary',
    statLabels: ['classes', 'subjects', 'examsScheduled', 'attendanceToday'],
    tabs: [
      ModuleTabConfig(
        label: 'Classes',
        endpoint: '/api/v1/academics/classes',
        columns: ['Name', 'Stream', 'Students', 'Class teacher'],
        fieldKeys: ['name', 'stream', 'students', 'classTeacher'],
      ),
      ModuleTabConfig(
        label: 'Subjects',
        endpoint: '/api/v1/academics/subjects',
        columns: ['Code', 'Name', 'Level', 'Teacher'],
        fieldKeys: ['code', 'name', 'level', 'teacher'],
      ),
      ModuleTabConfig(
        label: 'Timetable',
        endpoint: '/api/v1/academics/timetables',
        columns: ['Class', 'Day', 'Period', 'Subject', 'Room'],
        fieldKeys: ['className', 'day', 'period', 'subject', 'room'],
      ),
      ModuleTabConfig(
        label: 'Attendance',
        endpoint: '/api/v1/academics/attendance',
        columns: ['Date', 'Class', 'Present', 'Absent', 'Late'],
        fieldKeys: ['date', 'className', 'present', 'absent', 'late'],
      ),
      ModuleTabConfig(
        label: 'Exams',
        endpoint: '/api/v1/academics/exams',
        columns: ['Name', 'Term', 'Start', 'End', 'Status'],
        fieldKeys: ['name', 'term', 'startDate', 'endDate', 'status'],
      ),
    ],
  );

  static const boarding = ModuleHubConfig(
    eyebrow: 'Residential',
    title: 'Boarding',
    subtitle: 'Dormitories, room allocations, and occupancy',
    summaryEndpoint: '/api/v1/boarding/summary',
    statLabels: ['dormitories', 'occupancyPct', 'allocations', 'movementsToday'],
    tabs: [
      ModuleTabConfig(
        label: 'Dormitories',
        endpoint: '/api/v1/boarding/dormitories',
        columns: ['Name', 'Gender', 'Capacity', 'Occupied'],
        fieldKeys: ['name', 'gender', 'capacity', 'occupied'],
      ),
      ModuleTabConfig(
        label: 'Allocations',
        endpoint: '/api/v1/boarding/allocations',
        columns: ['Student', 'Dormitory', 'Room', 'Bed', 'Status'],
        fieldKeys: ['student', 'dormitory', 'room', 'bed', 'status'],
      ),
    ],
  );

  static const health = ModuleHubConfig(
    eyebrow: 'Clinic',
    title: 'Health',
    subtitle: 'Medical records, clinic visits, and medication tracking',
    summaryEndpoint: '/api/v1/health/summary',
    statLabels: ['records', 'visitsToday', 'medicationRequests', 'alerts'],
    tabs: [
      ModuleTabConfig(
        label: 'Medical records',
        endpoint: '/api/v1/health/records',
        columns: ['Student', 'Blood group', 'Allergies', 'Chronic'],
        fieldKeys: ['student', 'bloodGroup', 'allergies', 'chronic'],
      ),
      ModuleTabConfig(
        label: 'Clinic visits',
        endpoint: '/api/v1/health/visits',
        columns: ['Student', 'Date', 'Complaint', 'Outcome'],
        fieldKeys: ['student', 'visitDate', 'complaint', 'outcome'],
      ),
    ],
  );

  static const security = ModuleHubConfig(
    eyebrow: 'Campus',
    title: 'Security',
    subtitle: 'Gate passes, visitors, and clearance',
    summaryEndpoint: '/api/v1/security/summary',
    statLabels: ['gatePasses', 'visitorsOnCampus', 'clearancePending', 'exitsToday'],
    tabs: [
      ModuleTabConfig(
        label: 'Gate passes',
        endpoint: '/api/v1/security/gate-passes',
        columns: ['Student', 'Type', 'From', 'To', 'Status'],
        fieldKeys: ['student', 'type', 'validFrom', 'validTo', 'status'],
      ),
      ModuleTabConfig(
        label: 'Visitors',
        endpoint: '/api/v1/security/visitors',
        columns: ['Name', 'Purpose', 'Host', 'Check-in', 'Status'],
        fieldKeys: ['name', 'purpose', 'host', 'checkIn', 'status'],
      ),
    ],
  );

  static const discipline = ModuleHubConfig(
    eyebrow: 'Conduct',
    title: 'Discipline',
    subtitle: 'Behavior cases, sanctions, and follow-up',
    summaryEndpoint: '/api/v1/discipline/summary',
    statLabels: ['openCases', 'closedThisMonth', 'warnings'],
    tabs: [
      ModuleTabConfig(
        label: 'Cases',
        endpoint: '/api/v1/discipline/cases',
        columns: ['Student', 'Incident', 'Date', 'Sanction', 'Status'],
        fieldKeys: ['student', 'incident', 'date', 'sanction', 'status'],
      ),
    ],
  );

  static const transport = ModuleHubConfig(
    eyebrow: 'Fleet',
    title: 'Transport',
    subtitle: 'Vehicles, routes, and student pickup',
    summaryEndpoint: '/api/v1/transport/summary',
    statLabels: ['vehicles', 'routes', 'studentsOnRoute', 'onRouteNow'],
    tabs: [
      ModuleTabConfig(
        label: 'Vehicles',
        endpoint: '/api/v1/transport/vehicles',
        columns: ['Plate', 'Type', 'Capacity', 'Driver', 'Status'],
        fieldKeys: ['plate', 'type', 'capacity', 'driver', 'status'],
      ),
      ModuleTabConfig(
        label: 'Routes',
        endpoint: '/api/v1/transport/routes',
        columns: ['Name', 'Vehicle', 'Stops', 'Students'],
        fieldKeys: ['name', 'vehicle', 'stops', 'students'],
      ),
    ],
  );

  static const kitchen = ModuleHubConfig(
    eyebrow: 'Catering',
    title: 'Kitchen',
    subtitle: 'Meal schedules, dietary needs, and inventory',
    summaryEndpoint: '/api/v1/kitchen/summary',
    statLabels: ['mealsToday', 'inventoryLow', 'dietaryRestrictions'],
    tabs: [
      ModuleTabConfig(
        label: 'Meals',
        endpoint: '/api/v1/kitchen/meals',
        columns: ['Date', 'Meal', 'Menu', 'Notes'],
        fieldKeys: ['date', 'meal', 'menu', 'dietaryNotes'],
      ),
      ModuleTabConfig(
        label: 'Inventory',
        endpoint: '/api/v1/kitchen/inventory',
        columns: ['Item', 'Quantity', 'Unit', 'Reorder at'],
        fieldKeys: ['item', 'quantity', 'unit', 'reorderLevel'],
      ),
    ],
  );

  static const notifications = ModuleHubConfig(
    eyebrow: 'Comms',
    title: 'Notifications',
    subtitle: 'In-app, SMS, email, and push delivery',
    summaryEndpoint: '/api/v1/notifications/summary',
    statLabels: ['unread', 'alerts', 'highPriority'],
    tabs: [
      ModuleTabConfig(
        label: 'All',
        endpoint: '/api/v1/notifications',
        columns: ['Title', 'Body', 'Channel', 'Read', 'Created'],
        fieldKeys: ['title', 'body', 'channel', 'isRead', 'createdAt'],
      ),
    ],
  );

  static const parents = ModuleHubConfig(
    eyebrow: 'Community',
    title: 'Parents',
    subtitle: 'Guardian accounts and student links',
    summaryEndpoint: '/api/v1/parents/summary',
    statLabels: ['registered', 'linkedStudents', 'pendingLinks'],
    tabs: [
      ModuleTabConfig(
        label: 'Directory',
        endpoint: '/api/v1/parents',
        columns: ['Name', 'Email', 'Phone', 'Children'],
        fieldKeys: ['name', 'email', 'phone', 'children'],
      ),
    ],
  );
}
