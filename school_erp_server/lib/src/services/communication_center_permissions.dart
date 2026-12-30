import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';

/// Role-based capabilities for the Communication & Approval Center.
class CommunicationCenterPermissions {
  CommunicationCenterPermissions(this._rbac);

  final RbacService _rbac;

  Map<String, dynamic> forRole(ErpRole role) {
    return {
      'canAccessCenter': canAccessCenter(role),
      'canViewApprovals': canViewApprovals(role),
      'canActOnApprovals': _rbac.canReviewWorkflow(role) || role == ErpRole.headmaster || role == ErpRole.administration,
      'canViewAnnouncements': true,
      'canPublishAnnouncements': canPublishAnnouncements(role),
      'canViewMessages': true,
      'canSendMessages': canSendMessages(role),
      'canBroadcastEmergency': canBroadcastEmergency(role),
      'canViewAudit': canViewAudit(role),
      'visibleCategories': visibleCategories(role),
    };
  }

  bool canAccessCenter(ErpRole role) => true;

  bool canViewApprovals(ErpRole role) {
    if (role == ErpRole.parent) return false;
    return _rbac.canReviewWorkflow(role) ||
        role == ErpRole.headmaster ||
        role == ErpRole.administration ||
        role == ErpRole.superAdmin ||
        role == ErpRole.schoolDirector ||
        role == ErpRole.accountsStaff ||
        role == ErpRole.chiefAccountant;
  }

  bool canPublishAnnouncements(ErpRole role) {
    return _rbac.canManageNotifications(role) ||
        role == ErpRole.headmaster ||
        role == ErpRole.academicMaster ||
        role == ErpRole.classTeacher ||
        role == ErpRole.schoolSecretary ||
        role == ErpRole.schoolDirector;
  }

  bool canSendMessages(ErpRole role) {
    return role == ErpRole.parent ||
        _rbac.canManageParents(role) ||
        role == ErpRole.classTeacher ||
        role == ErpRole.subjectTeacher ||
        role == ErpRole.headmaster ||
        role == ErpRole.academicMaster ||
        role == ErpRole.schoolSecretary ||
        role == ErpRole.schoolDirector ||
        role == ErpRole.administration ||
        role == ErpRole.disciplineOfficer ||
        role == ErpRole.schoolDoctor ||
        role == ErpRole.schoolNurse ||
        role == ErpRole.headSecurity ||
        role == ErpRole.headChef ||
        role == ErpRole.headDriver ||
        role == ErpRole.headBoarding ||
        role == ErpRole.securityGuard;
  }

  bool canBroadcastEmergency(ErpRole role) {
    return role == ErpRole.headmaster ||
        role == ErpRole.headSecurity ||
        role == ErpRole.administration ||
        role == ErpRole.superAdmin ||
        role == ErpRole.schoolDirector;
  }

  bool canViewAudit(ErpRole role) {
    return role == ErpRole.administration ||
        role == ErpRole.superAdmin ||
        role == ErpRole.headmaster ||
        role == ErpRole.schoolDirector;
  }

  List<String> visibleCategories(ErpRole role) {
    final cats = <String>['notification'];
    if (canViewApprovals(role)) cats.add('approval');
    cats.addAll(['announcement', 'message']);
    if (canBroadcastEmergency(role) || role == ErpRole.securityGuard || role == ErpRole.headSecurity) {
      cats.add('emergency');
    }
    if (role == ErpRole.parent) {
      return ['notification', 'announcement', 'message', 'emergency'];
    }
    return cats;
  }
}
