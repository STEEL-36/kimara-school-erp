import 'package:school_erp_server/src/models/class_teacher.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';

/// Enforces class/subject teacher assignments against tenant school and roster.
class StaffScopeService {
  StaffScopeService(this._classTeachers, this._subjectTeachers);

  final ClassTeacherRepository _classTeachers;
  final SubjectTeacherRepository _subjectTeachers;

  Future<ClassTeacherAssignment> requireClassTeacher(TenantContext tenant, String userId) async {
    if (tenant.activeRole != ErpRole.classTeacher && tenant.activeRole != ErpRole.teacher) {
      throw TenantAccessDenied('Class teacher role required');
    }
    final assignment = await _classTeachers.getAssignment(userId);
    if (assignment == null) {
      throw TenantAccessDenied('No class assignment for this user');
    }
    tenant.assertSchoolAccess(tenant.activeSchoolId);
    return assignment;
  }

  Future<List<SubjectTeacherAssignment>> requireSubjectTeacher(TenantContext tenant, String userId) async {
    if (tenant.activeRole != ErpRole.subjectTeacher) {
      throw TenantAccessDenied('Subject teacher role required');
    }
    final assignments = await _subjectTeachers.getAssignments(userId);
    if (assignments.isEmpty) {
      throw TenantAccessDenied('No subject assignments for this user');
    }
    tenant.assertSchoolAccess(tenant.activeSchoolId);
    return assignments;
  }

  void assertStudentInClass(ClassTeacherAssignment assignment, StudentRegistration student) {
    if (student.className != assignment.className || student.streamName != assignment.streamName) {
      throw TenantAccessDenied('Student is not in your assigned class');
    }
  }

  void assertStudentInSubjectAssignments(
    List<SubjectTeacherAssignment> assignments,
    StudentRegistration student, {
    String? subject,
  }) {
    final match = assignments.any((a) {
      if (a.className != student.className || a.streamName != student.streamName) return false;
      if (subject != null && subject.isNotEmpty && a.subject != subject) return false;
      return true;
    });
    if (!match) {
      throw TenantAccessDenied('Student is not in your assigned class/subject');
    }
  }

  bool canAccessSchoolWideAcademic(ErpRole role) =>
      role == ErpRole.academicMaster || role == ErpRole.headmaster || role == ErpRole.schoolDirector;
}
