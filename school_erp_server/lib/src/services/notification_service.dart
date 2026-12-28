class NotificationService {
  Map<String, dynamic> realtimeConfig() {
    return {
      'push': true,
      'sms': true,
      'email': true,
      'websocket': true,
      'providerHints': {
        'push': 'firebase_messaging',
        'sms': 'pluggable_provider',
        'email': 'pluggable_provider',
      },
    };
  }

  Map<String, dynamic> workflowStageChanged({
    required String requestId,
    required String currentStage,
    required String status,
    required Map<String, bool> notificationChannels,
    String? escalationTargetRole,
  }) {
    final enabledChannels = <String>[
      for (final e in notificationChannels.entries)
        if (e.value) e.key,
    ];
    return {
      'event': 'workflow_stage_changed',
      'requestId': requestId,
      'currentStage': currentStage,
      'status': status,
      'channels': enabledChannels,
      if (escalationTargetRole != null) 'escalationTargetRole': escalationTargetRole,
      'queued': true,
    };
  }
}
