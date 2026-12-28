import 'dart:convert';

import 'package:school_erp_server/src/repositories/settings_repository.dart';

class SettingsService {
  SettingsService(this._repository);
  final SettingsRepository _repository;

  static const _workflowSlaKey = 'workflow_sla_profiles';
  static const _workflowNotificationChannelsKey = 'workflow_notification_channels';
  static const _workflowStageTimeoutsKey = 'workflow_stage_timeouts';
  static const _workflowEscalationMatrixKey = 'workflow_escalation_matrix';
  static const Map<String, int> _defaultSla = {
    'BOARDING': 72,
    'MEDICAL': 24,
    'DAY_SCHOLAR': 48,
  };
  static const Map<String, bool> _defaultNotificationChannels = {
    'IN_APP': true,
    'PUSH': true,
    'SMS': true,
    'EMAIL': false,
  };
  static const Map<String, int> _defaultStageTimeouts = {
    'teacherReview': 24,
    'classTeacherReview': 24,
    'boardingGuardianReview': 24,
    'healthReview': 12,
    'administrationApproval': 24,
    'securityClearance': 8,
  };
  static const Map<String, String> _defaultEscalationMatrix = {
    'teacherReview': 'classTeacher',
    'classTeacherReview': 'academicMaster',
    'boardingGuardianReview': 'administration',
    'healthReview': 'administration',
    'administrationApproval': 'superAdmin',
    'securityClearance': 'administration',
  };

  Future<Map<String, int>> getWorkflowSlaProfiles() async {
    final raw = await _repository.get(_workflowSlaKey);
    if (raw == null || raw.isEmpty) return _defaultSla;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = <String, int>{};
      for (final entry in decoded.entries) {
        final hours = int.tryParse(entry.value.toString());
        if (hours != null && hours > 0) parsed[entry.key.toUpperCase()] = hours;
      }
      if (parsed.isEmpty) return _defaultSla;
      return {
        ..._defaultSla,
        ...parsed,
      };
    } catch (_) {
      return _defaultSla;
    }
  }

  Future<Map<String, int>> updateWorkflowSlaProfiles(Map<String, dynamic> input) async {
    final normalized = <String, int>{};
    for (final type in const ['BOARDING', 'MEDICAL', 'DAY_SCHOLAR']) {
      final value = input[type];
      final parsed = int.tryParse(value?.toString() ?? '');
      if (parsed == null || parsed <= 0) {
        throw ArgumentError('Invalid SLA hours for $type');
      }
      normalized[type] = parsed;
    }
    await _repository.upsert(
      key: _workflowSlaKey,
      value: jsonEncode(normalized),
    );
    return normalized;
  }

  Future<Map<String, bool>> getWorkflowNotificationChannels() async {
    final raw = await _repository.get(_workflowNotificationChannelsKey);
    if (raw == null || raw.isEmpty) return _defaultNotificationChannels;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = <String, bool>{};
      for (final key in _defaultNotificationChannels.keys) {
        parsed[key] = decoded[key] == true;
      }
      return parsed;
    } catch (_) {
      return _defaultNotificationChannels;
    }
  }

  Future<Map<String, int>> getWorkflowStageTimeouts() async {
    final raw = await _repository.get(_workflowStageTimeoutsKey);
    if (raw == null || raw.isEmpty) return _defaultStageTimeouts;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = <String, int>{};
      for (final key in _defaultStageTimeouts.keys) {
        final hours = int.tryParse(decoded[key]?.toString() ?? '');
        parsed[key] = (hours == null || hours <= 0) ? _defaultStageTimeouts[key]! : hours;
      }
      return parsed;
    } catch (_) {
      return _defaultStageTimeouts;
    }
  }

  Future<Map<String, String>> getWorkflowEscalationMatrix() async {
    final raw = await _repository.get(_workflowEscalationMatrixKey);
    if (raw == null || raw.isEmpty) return _defaultEscalationMatrix;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final parsed = <String, String>{};
      for (final key in _defaultEscalationMatrix.keys) {
        parsed[key] = (decoded[key]?.toString().trim().isNotEmpty ?? false)
            ? decoded[key].toString()
            : _defaultEscalationMatrix[key]!;
      }
      return parsed;
    } catch (_) {
      return _defaultEscalationMatrix;
    }
  }

  Future<Map<String, dynamic>> getWorkflowPolicyBundle() async {
    final sla = await getWorkflowSlaProfiles();
    final channels = await getWorkflowNotificationChannels();
    final timeouts = await getWorkflowStageTimeouts();
    final escalation = await getWorkflowEscalationMatrix();
    return {
      'slaProfiles': sla,
      'notificationChannels': channels,
      'stageTimeouts': timeouts,
      'escalationMatrix': escalation,
    };
  }

  Future<Map<String, dynamic>> updateWorkflowPolicyBundle(Map<String, dynamic> input) async {
    final channelsInput = Map<String, dynamic>.from(input['notificationChannels'] as Map? ?? const {});
    final timeoutsInput = Map<String, dynamic>.from(input['stageTimeouts'] as Map? ?? const {});
    final escalationInput = Map<String, dynamic>.from(input['escalationMatrix'] as Map? ?? const {});

    final channels = <String, bool>{};
    for (final key in _defaultNotificationChannels.keys) {
      channels[key] = channelsInput[key] == true;
    }

    final timeouts = <String, int>{};
    for (final key in _defaultStageTimeouts.keys) {
      final parsed = int.tryParse(timeoutsInput[key]?.toString() ?? '');
      if (parsed == null || parsed <= 0) {
        throw ArgumentError('Invalid timeout hours for $key');
      }
      timeouts[key] = parsed;
    }

    final escalation = <String, String>{};
    for (final key in _defaultEscalationMatrix.keys) {
      final value = escalationInput[key]?.toString().trim() ?? '';
      if (value.isEmpty) {
        throw ArgumentError('Invalid escalation role for $key');
      }
      escalation[key] = value;
    }

    await _repository.upsert(
      key: _workflowNotificationChannelsKey,
      value: jsonEncode(channels),
    );
    await _repository.upsert(
      key: _workflowStageTimeoutsKey,
      value: jsonEncode(timeouts),
    );
    await _repository.upsert(
      key: _workflowEscalationMatrixKey,
      value: jsonEncode(escalation),
    );

    return {
      'notificationChannels': channels,
      'stageTimeouts': timeouts,
      'escalationMatrix': escalation,
    };
  }
}
