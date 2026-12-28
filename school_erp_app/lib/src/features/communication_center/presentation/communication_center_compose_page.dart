import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_audience_provider.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/message_audience_picker.dart';
import 'package:school_erp_app/src/features/communication_center/data/communication_center_repository.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class CommunicationCenterComposePage extends ConsumerStatefulWidget {
  const CommunicationCenterComposePage({super.key, required this.mode});

  /// announcement | emergency | message
  final String mode;

  @override
  ConsumerState<CommunicationCenterComposePage> createState() => _CommunicationCenterComposePageState();
}

class _CommunicationCenterComposePageState extends ConsumerState<CommunicationCenterComposePage> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  String _priority = 'MEDIUM';
  String _emergencyType = 'GENERAL';
  String _audienceType = 'PARENT'; // emergency initState sets BOTH
  String _targetScope = 'ALL';
  List<String> _targetRoles = const [];
  List<String> _targetUserIds = const [];
  String? _targetClassName;
  String? _targetStreamName;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.mode == 'emergency') {
      _audienceType = 'BOTH';
      _targetScope = 'ALL';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (widget.mode == 'message' || widget.mode == 'announcement' || widget.mode == 'emergency') {
      final audienceError = validateMessageAudience(
        audienceType: _audienceType,
        targetScope: _targetScope,
        targetRoles: _targetRoles,
        targetUserIds: _targetUserIds,
        targetClassName: _targetClassName,
      );
      if (audienceError != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(audienceError)));
        return;
      }
    }

    setState(() => _busy = true);
    try {
      final repo = ref.read(communicationCenterRepositoryProvider);
      final audienceOptions = await ref.read(communicationAudienceOptionsProvider.future);
      final audience = resolveOutgoingAudiencePayload(
        audienceType: _audienceType,
        targetScope: _targetScope,
        targetRoles: _targetRoles,
        targetUserIds: _targetUserIds,
        targetClassName: _targetClassName,
        targetStreamName: _targetStreamName,
        audienceOptions: audienceOptions,
      );
      switch (widget.mode) {
        case 'announcement':
          await repo.publishAnnouncement({
            'title': _title.text.trim(),
            'message': _body.text.trim(),
            'priority': _priority,
            ...audience,
          });
        case 'emergency':
          await repo.broadcastEmergency({
            'title': _title.text.trim().isEmpty ? context.l10n.communicationCenterEmergencyAlert : _title.text.trim(),
            'message': _body.text.trim(),
            'emergencyType': _emergencyType,
            ...audience,
          });
        case 'message':
          await repo.sendMessage({
            'subject': _title.text.trim(),
            'message': _body.text.trim(),
            ...audience,
          });
      }
      ref.invalidate(communicationCenterSummaryProvider);
      ref.invalidate(communicationCenterInboxProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.communicationCenterSentSuccessfully)));
        context.pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEmergency = widget.mode == 'emergency';
    return ErpPageScaffold(
      title: isEmergency ? context.l10n.communicationCenterEmergencyBroadcast : widget.mode == 'announcement' ? context.l10n.communicationCenterPublishAnnouncement : context.l10n.communicationCenterSendMessage,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: isEmergency ? context.l10n.communicationCenterAlertTitle : context.l10n.communicationCenterSubjectTitle,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (widget.mode == 'message' || widget.mode == 'announcement' || widget.mode == 'emergency') ...[
            MessageAudiencePicker(
              audienceType: _audienceType,
              targetScope: _targetScope,
              targetRoles: _targetRoles,
              targetUserIds: _targetUserIds,
              targetClassName: _targetClassName,
              targetStreamName: _targetStreamName,
              showEveryoneOption: widget.mode == 'emergency',
              onChanged: ({
                required audienceType,
                required targetScope,
                required targetRoles,
                required targetUserIds,
                targetClassName,
                targetStreamName,
              }) {
                setState(() {
                  _audienceType = audienceType;
                  _targetScope = targetScope;
                  _targetRoles = targetRoles;
                  _targetUserIds = targetUserIds;
                  _targetClassName = targetClassName;
                  _targetStreamName = targetStreamName;
                });
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (widget.mode == 'announcement')
            DropdownButtonFormField<String>(
              initialValue: _priority,
              decoration: InputDecoration(labelText: context.l10n.communicationCenterPriority, border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: 'HIGH', child: Text(context.l10n.highLabel)),
                DropdownMenuItem(value: 'MEDIUM', child: Text(context.l10n.mediumLabel)),
                DropdownMenuItem(value: 'LOW', child: Text(context.l10n.lowLabel)),
              ],
              onChanged: (v) => setState(() => _priority = v ?? 'MEDIUM'),
            ),
          if (isEmergency) ...[
            DropdownButtonFormField<String>(
              initialValue: _emergencyType,
              decoration: InputDecoration(labelText: context.l10n.communicationCenterEmergencyType, border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem(value: 'GENERAL', child: Text(context.l10n.communicationCenterGeneral)),
                DropdownMenuItem(value: 'SECURITY', child: Text(context.l10n.communicationCenterSecurity)),
                DropdownMenuItem(value: 'MEDICAL', child: Text(context.l10n.communicationCenterMedical)),
                DropdownMenuItem(value: 'WEATHER', child: Text(context.l10n.communicationCenterWeatherNaturalEvent)),
                DropdownMenuItem(value: 'LOCKDOWN', child: Text(context.l10n.communicationCenterLockdown)),
              ],
              onChanged: (v) => setState(() => _emergencyType = v ?? 'GENERAL'),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          TextField(
            controller: _body,
            decoration: InputDecoration(
              labelText: isEmergency ? context.l10n.communicationCenterEmergencyInstructions : context.l10n.message,
              border: const OutlineInputBorder(),
            ),
            maxLines: 6,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
                : Text(isEmergency ? context.l10n.communicationCenterBroadcastNow : context.l10n.send),
          ),
        ],
      ),
    );
  }
}
