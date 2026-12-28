/// Unified inbox item for the Communication & Approval Center.
class CommunicationItem {
  CommunicationItem({
    required this.id,
    required this.schoolId,
    required this.category,
    required this.sourceModule,
    required this.title,
    required this.body,
    this.priority = 'MEDIUM',
    this.status = 'UNREAD',
    this.actionRoute,
    this.actionType,
    this.resourceId,
    this.resourceType,
    this.targetRoles = const [],
    this.targetUserId,
    this.createdAt,
    this.readAt,
    this.metadata = const {},
  });

  final String id;
  final String schoolId;
  /// approval | notification | announcement | message | emergency
  final String category;
  final String sourceModule;
  final String title;
  final String body;
  final String priority;
  final String status;
  final String? actionRoute;
  final String? actionType;
  final String? resourceId;
  final String? resourceType;
  final List<String> targetRoles;
  final String? targetUserId;
  final String? createdAt;
  final String? readAt;
  final Map<String, dynamic> metadata;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'category': category,
        'sourceModule': sourceModule,
        'title': title,
        'body': body,
        'priority': priority,
        'status': status,
        if (actionRoute != null) 'actionRoute': actionRoute,
        if (actionType != null) 'actionType': actionType,
        if (resourceId != null) 'resourceId': resourceId,
        if (resourceType != null) 'resourceType': resourceType,
        'targetRoles': targetRoles,
        if (targetUserId != null) 'targetUserId': targetUserId,
        'createdAt': createdAt ?? DateTime.now().toUtc().toIso8601String(),
        if (readAt != null) 'readAt': readAt,
        'metadata': metadata,
      };

  CommunicationItem copyWith({
    String? status,
    String? readAt,
  }) =>
      CommunicationItem(
        id: id,
        schoolId: schoolId,
        category: category,
        sourceModule: sourceModule,
        title: title,
        body: body,
        priority: priority,
        status: status ?? this.status,
        actionRoute: actionRoute,
        actionType: actionType,
        resourceId: resourceId,
        resourceType: resourceType,
        targetRoles: targetRoles,
        targetUserId: targetUserId,
        createdAt: createdAt,
        readAt: readAt ?? this.readAt,
        metadata: metadata,
      );
}
