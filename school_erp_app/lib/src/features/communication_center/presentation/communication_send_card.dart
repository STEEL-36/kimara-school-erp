import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_audience_provider.dart';
import 'package:school_erp_app/src/features/communication_center/data/communication_center_repository.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/message_audience_picker.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Reusable send form wired to the communication center API + audience picker.
class CommunicationSendCard extends ConsumerStatefulWidget {
  const CommunicationSendCard({
    super.key,
    this.title,
    this.defaultAudienceType = 'PARENT',
    this.defaultTargetScope = 'ALL',
    this.parentsOnly = false,
    this.staffOnly = false,
    this.showEveryoneOption = false,
    this.showChannel = true,
    this.defaultChannel = 'INTERNAL',
    this.communicationTypes,
    this.defaultCommunicationType,
    this.extraFields,
    this.onSent,
    this.submitLabel,
  });

  final String? title;
  final String defaultAudienceType;
  final String defaultTargetScope;
  final bool parentsOnly;
  final bool staffOnly;
  final bool showEveryoneOption;
  final bool showChannel;
  final String defaultChannel;
  final List<(String value, String label)>? communicationTypes;
  final String? defaultCommunicationType;
  final List<Widget>? extraFields;
  final VoidCallback? onSent;
  final String? submitLabel;

  @override
  ConsumerState<CommunicationSendCard> createState() => _CommunicationSendCardState();
}

class _CommunicationSendCardState extends ConsumerState<CommunicationSendCard> {
  final _subject = TextEditingController();
  final _message = TextEditingController();
  late String _audienceType;
  late String _targetScope;
  List<String> _targetRoles = const [];
  List<String> _targetUserIds = const [];
  String? _targetClassName;
  String? _targetStreamName;
  late String _channel;
  String? _communicationType;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _audienceType = widget.parentsOnly
        ? 'PARENT'
        : widget.staffOnly
            ? 'STAFF'
            : widget.defaultAudienceType;
    _targetScope = widget.defaultTargetScope;
    _channel = widget.defaultChannel;
    _communicationType = widget.defaultCommunicationType ?? widget.communicationTypes?.firstOrNull?.$1;
  }

  @override
  void dispose() {
    _subject.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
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
    if (_message.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.message)));
      return;
    }

    setState(() => _busy = true);
    try {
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
      await ref.read(communicationCenterRepositoryProvider).sendMessage({
        'subject': _subject.text.trim(),
        'message': _message.text.trim(),
        'channel': _channel,
        if (_communicationType != null) 'communicationType': _communicationType,
        ...audience,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.communicationCenterSentSuccessfully)));
        _subject.clear();
        _message.clear();
        widget.onSent?.call();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.failedWithError('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.title != null) ...[
          Text(widget.title!, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.md),
        ],
        MessageAudiencePicker(
          audienceType: _audienceType,
          targetScope: _targetScope,
          targetRoles: _targetRoles,
          targetUserIds: _targetUserIds,
          targetClassName: _targetClassName,
          targetStreamName: _targetStreamName,
          showEveryoneOption: widget.showEveryoneOption,
          parentsOnly: widget.parentsOnly,
          staffOnly: widget.staffOnly,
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
        if (widget.communicationTypes != null && widget.communicationTypes!.isNotEmpty)
          DropdownButtonFormField<String>(
            initialValue: _communicationType,
            decoration: InputDecoration(labelText: l10n.typeLabel, border: const OutlineInputBorder()),
            items: [
              for (final t in widget.communicationTypes!)
                DropdownMenuItem(value: t.$1, child: Text(t.$2)),
            ],
            onChanged: (v) => setState(() => _communicationType = v),
          ),
        if (widget.communicationTypes != null) const SizedBox(height: AppSpacing.md),
        if (widget.showChannel) ...[
          DropdownButtonFormField<String>(
            initialValue: _channel,
            decoration: InputDecoration(labelText: l10n.hmChannel, border: const OutlineInputBorder()),
            items: [
              DropdownMenuItem(value: 'INTERNAL', child: Text(l10n.hmInternalNotice)),
              DropdownMenuItem(value: 'SMS', child: Text(l10n.hmSmsLabel)),
              DropdownMenuItem(value: 'EMAIL', child: Text(l10n.hmEmail)),
              DropdownMenuItem(value: 'APP', child: Text(l10n.hmInternalNotice)),
            ],
            onChanged: (v) => setState(() => _channel = v ?? 'INTERNAL'),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (widget.extraFields != null) ...[
          ...widget.extraFields!,
          const SizedBox(height: AppSpacing.md),
        ],
        TextField(
          controller: _subject,
          decoration: InputDecoration(labelText: l10n.hmSubject, border: const OutlineInputBorder()),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _message,
          decoration: InputDecoration(labelText: l10n.message, border: const OutlineInputBorder()),
          maxLines: 4,
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: _busy
              ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Text(widget.submitLabel ?? l10n.send),
        ),
      ],
    );
  }
}

/// Dialog wrapper for list-page "Send" actions.
Future<bool?> showCommunicationSendDialog(
  BuildContext context, {
  required String title,
  bool parentsOnly = false,
  bool staffOnly = false,
  bool showEveryoneOption = false,
  bool showChannel = true,
  String defaultAudienceType = 'PARENT',
  VoidCallback? onSent,
}) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: CommunicationSendCard(
            parentsOnly: parentsOnly,
            staffOnly: staffOnly,
            showEveryoneOption: showEveryoneOption,
            showChannel: showChannel,
            defaultAudienceType: defaultAudienceType,
            onSent: () {
              onSent?.call();
              Navigator.pop(ctx, true);
            },
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
      ],
    ),
  );
}
