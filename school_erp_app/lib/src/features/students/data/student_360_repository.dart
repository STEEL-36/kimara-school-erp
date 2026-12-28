import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/finance/data/finance_repository.dart';
import 'package:school_erp_app/src/features/student_leave/data/student_leave_repository.dart';
import 'package:school_erp_app/src/features/workflow/data/workflow_repository.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

/// Aggregates existing APIs into a Student 360 view — no new backend routes.
class Student360Snapshot {
  const Student360Snapshot({
    required this.invoices,
    required this.workflowRequests,
    required this.leaveRequests,
    required this.attendanceRecords,
    required this.healthVisits,
    required this.healthRecords,
    required this.disciplineCases,
    required this.gatePasses,
    this.subjectTeachers = const [],
    this.academicHistory = const [],
  });

  final List<Map<String, dynamic>> invoices;
  final List<Map<String, dynamic>> workflowRequests;
  final List<Map<String, dynamic>> leaveRequests;
  final List<Map<String, dynamic>> attendanceRecords;
  final List<Map<String, dynamic>> healthVisits;
  final List<Map<String, dynamic>> healthRecords;
  final List<Map<String, dynamic>> disciplineCases;
  final List<Map<String, dynamic>> gatePasses;
  final List<Map<String, dynamic>> subjectTeachers;
  final List<Map<String, dynamic>> academicHistory;
}

class Student360Repository {
  const Student360Repository(
    this._dio,
    this._finance,
    this._workflow,
    this._leave,
    this._academics,
  );

  final Dio _dio;
  final FinanceRepository _finance;
  final WorkflowRepository _workflow;
  final StudentLeaveRepository _leave;
  final AcademicStructureRepository _academics;

  Future<Student360Snapshot> load({
    required String studentId,
    required String studentName,
    required String roleHeader,
    String className = '',
    String streamName = '',
  }) async {
    final results = await Future.wait([
      _safeList(() async {
        final all = await _finance.listInvoices();
        return all
            .where((inv) => inv.studentId == studentId)
            .map((inv) => {
                  'id': inv.id,
                  'invoiceNo': inv.invoiceNo,
                  'amountDue': inv.amountDue,
                  'amountPaid': inv.amountPaid,
                  'status': inv.status,
                  'studentName': inv.studentName,
                })
            .toList();
      }),
      _safeList(() async {
        final items = await _workflow.listRequests(role: roleHeader);
        return _filterForStudent(items, studentId, studentName);
      }),
      _safeList(() async {
        final items = await _leave.listAll();
        return _filterForStudent(items, studentId, studentName);
      }),
      _safeCatalog('/api/v1/academics/attendance', studentId, studentName),
      _safeCatalog('/api/v1/health/visits', studentId, studentName),
      _safeCatalog('/api/v1/health/records', studentId, studentName),
      _safeCatalog('/api/v1/discipline/cases', studentId, studentName),
      _safeCatalog('/api/v1/security/gate-passes', studentId, studentName),
    ]);

    List<Map<String, dynamic>> subjectTeachers = [];
    List<Map<String, dynamic>> academicHistory = [];
    if (className.isNotEmpty) {
      try {
        subjectTeachers = await _academics.subjectTeachersForClass(
          roleHeader: roleHeader,
          className: className,
          streamName: streamName,
        );
      } catch (_) {}
    }
    try {
      academicHistory = await _academics.studentAcademicHistory(
        studentId: studentId,
        roleHeader: roleHeader,
      );
    } catch (_) {}

    return Student360Snapshot(
      invoices: results[0],
      workflowRequests: results[1],
      leaveRequests: results[2],
      attendanceRecords: results[3],
      healthVisits: results[4],
      healthRecords: results[5],
      disciplineCases: results[6],
      gatePasses: results[7],
      subjectTeachers: subjectTeachers,
      academicHistory: academicHistory,
    );
  }

  Future<List<Map<String, dynamic>>> _safeCatalog(
    String path,
    String studentId,
    String studentName,
  ) async {
    return _safeList(() async {
      final response = await _dio.get<Map<String, dynamic>>(path);
      final raw = response.data?['items'] as List<dynamic>? ?? [];
      return raw
          .map((e) => Map<String, dynamic>.from(e as Map))
          .where((r) => _recordMatchesStudent(r, studentId, studentName))
          .toList();
    });
  }

  Future<List<Map<String, dynamic>>> _safeList(
    Future<List<Map<String, dynamic>>> Function() loader,
  ) async {
    try {
      return await loader();
    } catch (_) {
      return [];
    }
  }

  List<Map<String, dynamic>> _filterForStudent(
    List<Map<String, dynamic>> items,
    String studentId,
    String studentName,
  ) {
    return items.where((item) => _recordMatchesStudent(item, studentId, studentName)).toList();
  }

  bool _recordMatchesStudent(Map<String, dynamic> record, String studentId, String studentName) {
    final nested = record['data'] is Map ? Map<String, dynamic>.from(record['data'] as Map) : record;
    final sid = nested['studentId']?.toString() ??
        nested['student_id']?.toString() ??
        record['studentId']?.toString() ??
        '';
    if (sid == studentId) return true;
    final name = nested['studentName']?.toString() ??
        nested['student']?.toString() ??
        nested['fullName']?.toString() ??
        record['studentName']?.toString() ??
        '';
    if (name.isEmpty) return false;
    return name.toLowerCase().contains(studentName.toLowerCase()) ||
        studentName.toLowerCase().contains(name.toLowerCase());
  }
}

final student360RepositoryProvider = Provider<Student360Repository>((ref) {
  return Student360Repository(
    ref.watch(dioProvider),
    ref.watch(financeRepositoryProvider),
    ref.watch(workflowRepositoryProvider),
    ref.watch(studentLeaveRepositoryProvider),
    ref.watch(academicStructureRepositoryProvider),
  );
});
