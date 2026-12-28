import 'package:school_erp_server/src/models/medical_leave_review.dart';
import 'package:school_erp_server/src/models/student_leave.dart';

abstract class StudentLeaveRepository {
  Future<List<StudentLeaveRequest>> listAll({String? schoolId});
  Future<List<StudentLeaveRequest>> listForParent(String parentUserId, {String? schoolId});
  Future<StudentLeaveRequest?> getById(String id);
  Future<StudentLeaveRequest?> getByWorkflowId(String workflowRequestId);
  Future<StudentLeaveRequest> save(StudentLeaveRequest request);
  Future<MedicalLeaveReview?> getMedicalReview(String leaveRequestId);
  Future<MedicalLeaveReview> saveMedicalReview(MedicalLeaveReview review);
  Future<void> addAudit(String schoolId, Map<String, dynamic> entry);
  Future<List<Map<String, dynamic>>> listAudit({String? schoolId, String? leaveId});
}

class InMemoryStudentLeaveRepository implements StudentLeaveRepository {
  static final shared = InMemoryStudentLeaveRepository._();
  InMemoryStudentLeaveRepository._();
  factory InMemoryStudentLeaveRepository.test() => InMemoryStudentLeaveRepository._();

  final _items = <String, StudentLeaveRequest>{};
  final _medical = <String, MedicalLeaveReview>{};
  final _audit = <Map<String, dynamic>>[];

  @override
  Future<List<StudentLeaveRequest>> listAll({String? schoolId}) async {
    final all = _items.values.toList();
    if (schoolId == null || schoolId.isEmpty) return all;
    return all.where((l) => l.schoolId == schoolId).toList();
  }

  @override
  Future<List<StudentLeaveRequest>> listForParent(String parentUserId, {String? schoolId}) async {
    var items = _items.values.where((l) => l.parentUserId == parentUserId);
    if (schoolId != null && schoolId.isNotEmpty) {
      items = items.where((l) => l.schoolId == schoolId);
    }
    return items.toList();
  }

  @override
  Future<StudentLeaveRequest?> getById(String id) async => _items[id];

  @override
  Future<StudentLeaveRequest?> getByWorkflowId(String workflowRequestId) async {
    for (final l in _items.values) {
      if (l.workflowRequestId == workflowRequestId) return l;
    }
    return null;
  }

  @override
  Future<StudentLeaveRequest> save(StudentLeaveRequest request) async {
    _items[request.id] = request;
    return request;
  }

  @override
  Future<MedicalLeaveReview?> getMedicalReview(String leaveRequestId) async => _medical[leaveRequestId];

  @override
  Future<MedicalLeaveReview> saveMedicalReview(MedicalLeaveReview review) async {
    _medical[review.leaveRequestId] = review;
    return review;
  }

  @override
  Future<void> addAudit(String schoolId, Map<String, dynamic> entry) async {
    _audit.add({...entry, 'schoolId': schoolId, 'at': DateTime.now().toUtc().toIso8601String()});
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit({String? schoolId, String? leaveId}) async {
    return _audit.where((e) {
      if (schoolId != null && e['schoolId'] != schoolId) return false;
      if (leaveId != null && e['leaveId'] != leaveId) return false;
      return true;
    }).toList();
  }
}
