import 'package:school_erp_server/src/models/communication_item.dart';
import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/headmaster_repository.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/communication_center_permissions.dart';
import 'package:school_erp_server/src/services/erp_modules_service.dart';
import 'package:school_erp_server/src/services/message_audience_resolver.dart';
import 'package:school_erp_server/src/services/parent_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_alerts_service.dart';
import 'package:school_erp_server/src/services/student_leave_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';

class CommunicationCenterService {
  CommunicationCenterService({
    required CommunicationCenterRepository repository,
    required RbacService rbac,
    required WorkflowActionService workflowActions,
    required StudentLeaveService studentLeave,
    required ErpModulesService modules,
    required ParentService parentService,
    required AcademicStructureService academicStructure,
    MessageAudienceResolver? audienceResolver,
    HeadmasterRepository? headmasterRepo,
    SchoolAlertsService? alerts,
    CommunicationCenterPermissions? permissions,
  })  : _repo = repository,
        _rbac = rbac,
        _workflow = workflowActions,
        _leave = studentLeave,
        _modules = modules,
        _parent = parentService,
        _academics = academicStructure,
        _audience = audienceResolver,
        _headmasterRepo = headmasterRepo ?? InMemoryHeadmasterRepository(),
        _alerts = alerts ?? SchoolAlertsService(),
        _permissions = permissions ?? CommunicationCenterPermissions(rbac);

  final CommunicationCenterRepository _repo;
  final RbacService _rbac;
  final WorkflowActionService _workflow;
  final StudentLeaveService _leave;
  final ErpModulesService _modules;
  final ParentService _parent;
  final AcademicStructureService _academics;
  final MessageAudienceResolver? _audience;
  final HeadmasterRepository _headmasterRepo;
  final SchoolAlertsService _alerts;
  final CommunicationCenterPermissions _permissions;

  Map<String, dynamic> permissionsFor(ErpRole role) => _permissions.forRole(role);

  Future<Map<String, dynamic>> audienceOptions({required String schoolId}) async {
    final resolver = _audience;
    if (resolver == null) {
      return {'staffRoles': [], 'staff': [], 'parents': [], 'classes': []};
    }
    return resolver.audienceOptions(schoolId);
  }

  Future<Map<String, dynamic>> summary({
    required ErpRole role,
    required String userId,
    String? schoolId,
  }) async {
    final inbox = await inboxFor(
      role: role,
      userId: userId,
      schoolId: schoolId ?? 'sch-1',
    );
    final unread = inbox.where((i) => i['status'] == 'UNREAD').length;
    final approvals = inbox.where((i) => i['category'] == 'approval').length;
    final emergencies = inbox.where((i) => i['category'] == 'emergency').length;
    final messages = inbox.where((i) => i['category'] == 'message').length;
  return {
      'stats': {
        'total': inbox.length,
        'unread': unread,
        'approvals': approvals,
        'emergencies': emergencies,
        'messages': messages,
        'announcements': inbox.where((i) => i['category'] == 'announcement').length,
      },
      'permissions': permissionsFor(role),
    };
  }

  Future<List<Map<String, dynamic>>> inboxFor({
    required ErpRole role,
    required String userId,
    required String schoolId,
    String? category,
  }) async {
    final items = <CommunicationItem>[];
    items.addAll(await _aggregateApprovals(role: role, schoolId: schoolId));
    items.addAll(await _aggregateNotifications(role: role, schoolId: schoolId));
    items.addAll(await _aggregateAnnouncements(role: role, userId: userId, schoolId: schoolId));
    items.addAll(await _aggregateMessages(role: role, userId: userId, schoolId: schoolId));
    items.addAll(await _aggregateEmergencies(role: role, schoolId: schoolId));
    items.addAll(
      (await _repo.listStored(schoolId: schoolId)).where((i) => _itemVisibleToUser(i, userId: userId, role: role)),
    );

    final visible = _permissions.visibleCategories(role);
    var filtered = items.where((i) => visible.contains(i.category)).toList();

    if (category != null && category != 'all') {
      filtered = filtered.where((i) => i.category == category).toList();
    }

    filtered.sort((a, b) => (b.createdAt ?? '').compareTo(a.createdAt ?? ''));

    final result = <Map<String, dynamic>>[];
    for (final item in filtered) {
      final read = await _repo.isRead(userId, item.id);
      final ack = await _repo.isAcknowledged(userId, item.id);
      var status = item.status;
      if (read) status = 'READ';
      if (ack) status = 'ACKNOWLEDGED';
      result.add(item.copyWith(status: status).toJson());
    }
    return result;
  }

  Future<List<Map<String, dynamic>>> approvalsFor({
    required ErpRole role,
    required String schoolId,
  }) async {
    final items = await _aggregateApprovals(role: role, schoolId: schoolId);
    return items.map((i) => i.toJson()).toList();
  }

  Future<Map<String, dynamic>> markRead({
    required String userId,
    required ErpRole role,
    required String itemId,
    required String schoolId,
  }) async {
    await _repo.markRead(userId, itemId);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: userId,
      actorRole: role.name,
      action: 'MARK_READ',
      detail: 'Marked communication item $itemId as read',
    );
    return {'ok': true, 'itemId': itemId, 'status': 'READ'};
  }

  Future<Map<String, dynamic>> acknowledgeEmergency({
    required String userId,
    required ErpRole role,
    required String itemId,
    required String schoolId,
  }) async {
    final item = await _repo.getById(itemId);
    if (item == null) throw StateError('Item not found');
    if (item.category != 'emergency') throw StateError('Only emergency alerts can be acknowledged');
    await _repo.acknowledge(userId, itemId);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: userId,
      actorRole: role.name,
      action: 'ACKNOWLEDGE_EMERGENCY',
      detail: item.title,
      metadata: {'itemId': itemId},
    );
    return {'ok': true, 'itemId': itemId, 'status': 'ACKNOWLEDGED'};
  }

  Future<Map<String, dynamic>> publishAnnouncement({
    required String userId,
    required ErpRole role,
    required String schoolId,
    required Map<String, dynamic> body,
  }) async {
    if (!_permissions.canPublishAnnouncements(role)) {
      throw StateError('Role cannot publish announcements');
    }
    final title = body['title'] as String? ?? '';
    final message = body['message'] as String? ?? body['body'] as String? ?? '';
    if (title.trim().isEmpty) throw StateError('Title is required');

    final target = MessageAudienceTarget.fromBody(body);
    final batchId = 'ann-${DateTime.now().millisecondsSinceEpoch}';
    final recipients = await _resolveRecipients(schoolId, target);
    final summary = _audience?.describeTarget(target, recipientCount: recipients.length) ?? 'Recipients';

    final saved = <Map<String, dynamic>>[];
    for (final recipient in recipients) {
      final item = CommunicationItem(
        id: '$batchId-${recipient.id}',
        schoolId: schoolId,
        category: 'announcement',
        sourceModule: 'communication_center',
        title: title,
        body: message,
        priority: (body['priority'] as String? ?? 'MEDIUM').toUpperCase(),
        targetRoles: target.targetRoles,
        targetUserId: recipient.id,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        metadata: {
          'publishedBy': userId,
          'publishedByRole': role.name,
          'audienceType': target.audienceType,
          'targetScope': target.targetScope,
          'batchId': batchId,
          'recipientSummary': summary,
          'recipientName': recipient.fullName,
          if (target.targetClassName != null) 'targetClassName': target.targetClassName,
          if (target.targetStreamName != null) 'targetStreamName': target.targetStreamName,
        },
      );
      await _repo.save(item);
      saved.add(item.toJson());
    }

    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: userId,
      actorRole: role.name,
      action: 'PUBLISH_ANNOUNCEMENT',
      detail: title,
      metadata: {'batchId': batchId, 'recipientCount': recipients.length, 'recipientSummary': summary},
    );
    return {'batchId': batchId, 'recipientCount': recipients.length, 'recipientSummary': summary, 'items': saved};
  }

  Future<Map<String, dynamic>> sendMessage({
    required String userId,
    required ErpRole role,
    required String schoolId,
    required Map<String, dynamic> body,
  }) async {
    if (!_permissions.canSendMessages(role)) {
      throw StateError('Role cannot send messages');
    }
    if (role == ErpRole.parent) {
      return _parent.sendMessage(userId, body, schoolId: schoolId);
    }
    final subjectRaw = body['subject'] as String? ?? '';
    final message = body['message'] as String? ?? '';
    if (message.trim().isEmpty) throw StateError('Message is required');

    final target = MessageAudienceTarget.fromBody(body);
    final subject = subjectRaw.trim().isEmpty ? 'School message' : subjectRaw.trim();
    final batchId = 'msg-${DateTime.now().millisecondsSinceEpoch}';
    final recipients = await _resolveRecipients(schoolId, target);
    final summary = _audience?.describeTarget(target, recipientCount: recipients.length) ?? 'Recipients';

    final saved = <Map<String, dynamic>>[];
    for (final recipient in recipients) {
      if (target.audienceType == 'PARENT') {
        final record = await _parent.deliverStaffMessage(
          parentUserId: recipient.id,
          schoolId: schoolId,
          subject: subject,
          message: message,
          senderId: userId,
          senderRole: role.name,
          batchId: batchId,
        );
        saved.add(record);
      } else {
        final item = CommunicationItem(
          id: '$batchId-${recipient.id}',
          schoolId: schoolId,
          category: 'message',
          sourceModule: 'communication_center',
          title: subject,
          body: message,
          priority: 'MEDIUM',
          targetUserId: recipient.id,
          createdAt: DateTime.now().toUtc().toIso8601String(),
          metadata: {
            'senderId': userId,
            'senderRole': role.name,
            'audienceType': target.audienceType,
            'targetScope': target.targetScope,
            'batchId': batchId,
            'recipientSummary': summary,
            'recipientName': recipient.fullName,
            if (body['channel'] != null) 'channel': body['channel'],
            if (body['communicationType'] != null) 'communicationType': body['communicationType'],
          },
        );
        await _repo.save(item);
        saved.add(item.toJson());
      }
    }

    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: userId,
      actorRole: role.name,
      action: 'SEND_MESSAGE',
      detail: subject,
      metadata: {'batchId': batchId, 'recipientCount': recipients.length, 'recipientSummary': summary},
    );
    return {'batchId': batchId, 'recipientCount': recipients.length, 'recipientSummary': summary, 'items': saved};
  }

  Future<Map<String, dynamic>> broadcastEmergency({
    required String userId,
    required ErpRole role,
    required String schoolId,
    required Map<String, dynamic> body,
  }) async {
    if (!_permissions.canBroadcastEmergency(role)) {
      throw StateError('Role cannot broadcast emergency alerts');
    }
    final title = body['title'] as String? ?? 'Emergency alert';
    final message = body['message'] as String? ?? '';
    if (message.trim().isEmpty) throw StateError('Emergency message is required');

    final target = MessageAudienceTarget.fromBody({
      ...body,
      if (!body.containsKey('audienceType')) 'audienceType': 'BOTH',
      if (!body.containsKey('targetScope')) 'targetScope': 'ALL',
    });
    final batchId = 'emg-${DateTime.now().millisecondsSinceEpoch}';
    final recipients = await _resolveRecipients(schoolId, target);
    final summary = _audience?.describeTarget(target, recipientCount: recipients.length) ?? 'Recipients';
    final emergencyType = body['emergencyType'] ?? 'GENERAL';

    final saved = <Map<String, dynamic>>[];
    for (final recipient in recipients) {
      final item = CommunicationItem(
        id: '$batchId-${recipient.id}',
        schoolId: schoolId,
        category: 'emergency',
        sourceModule: 'security',
        title: title,
        body: message,
        priority: 'HIGH',
        status: 'UNREAD',
        actionType: 'ACKNOWLEDGE',
        targetUserId: recipient.id,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        metadata: {
          'broadcastBy': userId,
          'broadcastByRole': role.name,
          'emergencyType': emergencyType,
          'audienceType': target.audienceType,
          'targetScope': target.targetScope,
          'batchId': batchId,
          'recipientSummary': summary,
          'recipientName': recipient.fullName,
          if (target.targetClassName != null) 'targetClassName': target.targetClassName,
          if (target.targetStreamName != null) 'targetStreamName': target.targetStreamName,
        },
      );
      await _repo.save(item);
      saved.add(item.toJson());
    }

    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: userId,
      actorRole: role.name,
      action: 'BROADCAST_EMERGENCY',
      detail: title,
      metadata: {'batchId': batchId, 'recipientCount': recipients.length, 'recipientSummary': summary, 'emergencyType': emergencyType},
    );
    return {'batchId': batchId, 'recipientCount': recipients.length, 'recipientSummary': summary, 'items': saved};
  }

  Future<List<Map<String, dynamic>>> auditLog({
    required ErpRole role,
    String? schoolId,
    int limit = 100,
  }) async {
    if (!_permissions.canViewAudit(role)) {
      throw StateError('Role cannot view communication audit log');
    }
    return _repo.listAudit(schoolId: schoolId, limit: limit);
  }

  Future<List<CommunicationItem>> _aggregateApprovals({
    required ErpRole role,
    required String schoolId,
  }) async {
    if (!_permissions.canViewApprovals(role)) return [];

    final items = <CommunicationItem>[];

    final workflows = await _workflow.listRequests(actorRole: role);
    for (final w in workflows.where((r) => (r['status'] ?? '') == 'PENDING')) {
      final requestId = w['requestId'] as String? ?? '';
      final wfType = w['workflowType'] as String? ?? w['requestType'] as String? ?? 'WORKFLOW';
      items.add(CommunicationItem(
        id: 'appr-wf-$requestId',
        schoolId: schoolId,
        category: 'approval',
        sourceModule: 'workflow',
        title: 'Workflow: $wfType',
        body: 'Stage: ${w['currentStage']} · Student ${w['studentId'] ?? '—'}',
        priority: 'HIGH',
        status: 'PENDING_ACTION',
        actionRoute: '/workflow/requests',
        actionType: 'REVIEW',
        resourceId: requestId,
        resourceType: 'workflow_request',
        createdAt: w['createdAt'] as String?,
        metadata: Map<String, dynamic>.from(w),
      ));
    }

    final leaves = await _leave.listPendingForRole(role, schoolId: schoolId);
    for (final l in leaves) {
      items.add(CommunicationItem(
        id: 'appr-leave-${l['id']}',
        schoolId: schoolId,
        category: 'approval',
        sourceModule: 'leave',
        title: 'Leave: ${l['studentName']}',
        body: '${l['reason']} · ${l['departureDate']} → ${l['returnDate']}',
        priority: 'HIGH',
        status: 'PENDING_ACTION',
        actionRoute: '/student-leave/${l['id']}/review',
        actionType: 'REVIEW',
        resourceId: l['id'] as String?,
        resourceType: 'student_leave',
        createdAt: l['createdAt'] as String?,
        metadata: Map<String, dynamic>.from(l),
      ));
    }

    if (_rbac.canManageAcademics(role) || role == ErpRole.headmaster) {
      final marks = await _academics.listPendingMarkApprovals();
      for (final m in marks) {
        items.add(CommunicationItem(
          id: 'appr-marks-${m.id}',
          schoolId: schoolId,
          category: 'approval',
          sourceModule: 'academics',
          title: 'Marks: ${m.className} ${m.subject}',
          body: '${m.examName} · ${m.status}',
          priority: 'MEDIUM',
          status: 'PENDING_ACTION',
          actionRoute: '/academics/marks',
          resourceId: m.id,
          resourceType: 'mark_sheet',
        ));
      }
    }

    if (role == ErpRole.headmaster || role == ErpRole.administration) {
      final hmApprovals = await _headmasterRepo.listApprovals();
      for (final a in hmApprovals.where((x) => x.status == 'PENDING')) {
        items.add(CommunicationItem(
          id: 'appr-hm-${a.id}',
          schoolId: schoolId,
          category: 'approval',
          sourceModule: 'headmaster',
          title: a.title,
          body: '${a.category} · ${a.requestedBy}',
          priority: 'HIGH',
          status: 'PENDING_ACTION',
          actionRoute: '/headmaster/approvals',
          resourceId: a.id,
          resourceType: 'headmaster_approval',
          createdAt: a.requestDate,
        ));
      }
    }

    if (_rbac.canAccessFinance(role)) {
      items.add(CommunicationItem(
        id: 'appr-finance-fees',
        schoolId: schoolId,
        category: 'approval',
        sourceModule: 'finance',
        title: 'Fee waivers pending review',
        body: '2 concession requests await accounts approval',
        priority: 'MEDIUM',
        status: 'PENDING_ACTION',
        actionRoute: '/finance',
        resourceType: 'fee_waiver',
      ));
    }

    return items;
  }

  Future<List<CommunicationItem>> _aggregateNotifications({
    required ErpRole role,
    required String schoolId,
  }) async {
    final records = await _modules.notificationsInbox(role);
    return records.map((r) => _fromErpRecord(r, schoolId)).toList();
  }

  Future<List<CommunicationItem>> _aggregateAnnouncements({
    required ErpRole role,
    required String userId,
    required String schoolId,
  }) async {
    final items = <CommunicationItem>[];

    if (role == ErpRole.parent) {
      final anns = await _parent.announcements(userId, schoolId: schoolId);
      for (final a in anns) {
        items.add(CommunicationItem(
          id: 'ann-parent-${a['id']}',
          schoolId: schoolId,
          category: 'announcement',
          sourceModule: 'parent_portal',
          title: a['title'] as String? ?? 'Announcement',
          body: a['body'] as String? ?? a['message'] as String? ?? '',
          priority: (a['priority'] as String? ?? 'MEDIUM').toUpperCase(),
          createdAt: a['publishedAt'] as String? ?? a['createdAt'] as String?,
          actionRoute: '/parent/announcements',
        ));
      }
    }

    final academicAnns = await _academics.listAnnouncements();
    for (final a in academicAnns) {
      items.add(CommunicationItem(
        id: 'ann-acad-${a.id}',
        schoolId: schoolId,
        category: 'announcement',
        sourceModule: 'academics',
        title: a.title,
        body: a.body,
        priority: 'MEDIUM',
        createdAt: a.createdAt,
        actionRoute: '/academics/communications',
        metadata: {'category': a.category, 'channels': a.channels},
      ));
    }

    return items;
  }

  Future<List<CommunicationItem>> _aggregateMessages({
    required ErpRole role,
    required String userId,
    required String schoolId,
  }) async {
    if (role == ErpRole.parent) {
      final msgs = await _parent.messages(userId, schoolId: schoolId);
      return msgs.map((m) {
        return CommunicationItem(
          id: 'msg-${m['id']}',
          schoolId: schoolId,
          category: 'message',
          sourceModule: 'parent_portal',
          title: m['subject'] as String? ?? 'Message',
          body: m['preview'] as String? ?? m['message'] as String? ?? '',
          priority: 'MEDIUM',
          status: (m['isRead'] == true) ? 'READ' : 'UNREAD',
          createdAt: m['sentAt'] as String? ?? m['createdAt'] as String?,
          actionRoute: '/parent/messages',
          metadata: Map<String, dynamic>.from(m),
        );
      }).toList();
    }

    return [];
  }

  Future<List<MessageRecipient>> _resolveRecipients(String schoolId, MessageAudienceTarget target) async {
    final resolver = _audience;
    if (resolver == null) {
      throw StateError('Audience targeting is not configured');
    }
    final recipients = await resolver.resolve(schoolId: schoolId, target: target);
    if (recipients.isEmpty) throw StateError('No recipients match your selection');
    return recipients;
  }

  bool _itemVisibleToUser(CommunicationItem item, {required String userId, required ErpRole role}) {
    if (item.sourceModule != 'communication_center') return true;
    if (item.targetUserId != null && item.targetUserId!.isNotEmpty) {
      return item.targetUserId == userId;
    }
    if (item.targetRoles.isNotEmpty) {
      return item.targetRoles.contains(role.name) ||
          item.targetRoles.contains('all') ||
          item.targetRoles.contains(role.name.toLowerCase());
    }
    return true;
  }

  Future<List<CommunicationItem>> _aggregateEmergencies({
    required ErpRole role,
    required String schoolId,
  }) async {
    final alerts = _alerts.forRole(role);
    return alerts
        .where((a) => (a['priority'] as String? ?? '') == 'HIGH')
        .map(
          (a) => CommunicationItem(
            id: 'emg-alert-${a['title']?.hashCode}',
            schoolId: schoolId,
            category: 'emergency',
            sourceModule: _moduleFromAlertType(a['type'] as String?),
            title: a['title'] as String? ?? 'Alert',
            body: '${a['type']} · ${a['priority']} priority',
            priority: 'HIGH',
            status: 'UNREAD',
            actionRoute: a['route'] as String?,
            actionType: 'ACKNOWLEDGE',
            metadata: Map<String, dynamic>.from(a),
          ),
        )
        .toList();
  }

  CommunicationItem _fromErpRecord(ErpRecord record, String schoolId) {
    final f = record.fields;
    final channel = f['channel'] as String? ?? 'NOTIFICATION';
    final isAlert = channel == 'ALERT';
    return CommunicationItem(
      id: 'notif-${record.id}',
      schoolId: schoolId,
      category: isAlert ? 'emergency' : 'notification',
      sourceModule: f['alertType'] as String? ?? 'notifications',
      title: f['title'] as String? ?? 'Notification',
      body: f['body'] as String? ?? '',
      priority: (f['priority'] as String? ?? 'MEDIUM').toUpperCase(),
      status: f['isRead'] == true ? 'READ' : 'UNREAD',
      actionRoute: f['route'] as String?,
      createdAt: f['createdAt'] as String?,
    );
  }

  String _moduleFromAlertType(String? type) {
    switch (type?.toUpperCase()) {
      case 'SECURITY':
        return 'security';
      case 'HEALTH':
        return 'medical';
      case 'BOARDING':
        return 'boarding';
      case 'DISCIPLINE':
        return 'discipline';
      case 'TRANSPORT':
        return 'transport';
      default:
        return 'operations';
    }
  }
}
