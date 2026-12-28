import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_streams_dropdown.dart';
import 'package:school_erp_app/src/features/communication_center/providers/communication_center_audience_provider.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Industry-standard audience picker: Staff/Parents → All / Role / Individual / Class batch.
class MessageAudiencePicker extends ConsumerStatefulWidget {
  const MessageAudiencePicker({
    super.key,
    required this.audienceType,
    required this.targetScope,
    required this.targetRoles,
    required this.targetUserIds,
    required this.targetClassName,
    required this.targetStreamName,
    required this.onChanged,
    this.showEveryoneOption = false,
    this.parentsOnly = false,
    this.staffOnly = false,
  });

  final String audienceType;
  final bool showEveryoneOption;
  final bool parentsOnly;
  final bool staffOnly;
  final String targetScope;
  final List<String> targetRoles;
  final List<String> targetUserIds;
  final String? targetClassName;
  final String? targetStreamName;
  final void Function({
    required String audienceType,
    required String targetScope,
    required List<String> targetRoles,
    required List<String> targetUserIds,
    String? targetClassName,
    String? targetStreamName,
  }) onChanged;

  @override
  ConsumerState<MessageAudiencePicker> createState() => _MessageAudiencePickerState();
}

class _MessageAudiencePickerState extends ConsumerState<MessageAudiencePicker> {
  String _search = '';

  void _emit({
    String? audienceType,
    String? targetScope,
    List<String>? targetRoles,
    List<String>? targetUserIds,
    String? targetClassName,
    String? targetStreamName,
  }) {
    widget.onChanged(
      audienceType: audienceType ?? widget.audienceType,
      targetScope: targetScope ?? widget.targetScope,
      targetRoles: targetRoles ?? widget.targetRoles,
      targetUserIds: targetUserIds ?? widget.targetUserIds,
      targetClassName: targetClassName ?? widget.targetClassName,
      targetStreamName: targetStreamName ?? widget.targetStreamName,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final optionsAsync = ref.watch(communicationAudienceOptionsProvider);
    final isStaff = widget.audienceType == 'STAFF';
    final showStaff = !widget.parentsOnly;
    final showParents = !widget.staffOnly;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.communicationCenterSendTo, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        if (showStaff && showParents)
          SegmentedButton<String>(
            segments: [
              if (widget.showEveryoneOption)
                ButtonSegment(value: 'BOTH', label: Text(l10n.communicationCenterAudienceEveryone)),
              ButtonSegment(value: 'STAFF', label: Text(l10n.communicationCenterAudienceStaff)),
              ButtonSegment(value: 'PARENT', label: Text(l10n.communicationCenterAudienceParents)),
            ],
            selected: {widget.audienceType},
            onSelectionChanged: (selected) {
              final next = selected.first;
              _emit(
                audienceType: next,
                targetScope: 'ALL',
                targetRoles: const [],
                targetUserIds: const [],
                targetClassName: null,
                targetStreamName: null,
              );
            },
          )
        else
          InputDecorator(
            decoration: InputDecoration(
              labelText: l10n.communicationCenterSendTo,
              border: const OutlineInputBorder(),
            ),
            child: Text(widget.parentsOnly ? l10n.communicationCenterAudienceParents : l10n.communicationCenterAudienceStaff),
          ),
        const SizedBox(height: AppSpacing.md),
        if (widget.audienceType != 'BOTH') ...[
          DropdownButtonFormField<String>(
            key: ValueKey('scope-${widget.audienceType}'),
            initialValue: widget.targetScope,
            decoration: InputDecoration(
              labelText: l10n.communicationCenterRecipientScope,
              border: const OutlineInputBorder(),
            ),
            items: [
              DropdownMenuItem(value: 'ALL', child: Text(isStaff ? l10n.communicationCenterAllStaff : l10n.communicationCenterAllParents)),
              if (isStaff)
                DropdownMenuItem(value: 'ROLE', child: Text(l10n.communicationCenterByRole)),
              DropdownMenuItem(
                value: 'INDIVIDUAL',
                child: Text(isStaff ? l10n.communicationCenterSelectStaff : l10n.communicationCenterSelectParent),
              ),
              if (!isStaff)
                DropdownMenuItem(value: 'CLASS', child: Text(l10n.communicationCenterByClassBatch)),
            ],
            onChanged: (v) => _emit(
              targetScope: v ?? 'ALL',
              targetRoles: const [],
              targetUserIds: const [],
              targetClassName: null,
              targetStreamName: null,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          optionsAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text(l10n.failedWithError('$e')),
            data: (data) => _buildScopeDetails(context, data),
          ),
        ] else
          Text(
            l10n.communicationCenterEveryoneHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }

  Widget _buildScopeDetails(BuildContext context, Map<String, dynamic> data) {
    final l10n = context.l10n;
    switch (widget.targetScope) {
      case 'ROLE':
        final roles = (data['staffRoles'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final staff = (data['staff'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        if (roles.isEmpty) {
          return Text(l10n.communicationCenterNoRolesAvailable);
        }
        final matching = staffInRoles(staff, widget.targetRoles);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final role in roles)
                  FilterChip(
                    label: Text(role['label'] as String? ?? role['code'] as String? ?? ''),
                    selected: widget.targetRoles.contains(role['code']),
                    onSelected: (selected) {
                      final nextRoles = List<String>.from(widget.targetRoles);
                      final code = role['code'] as String? ?? '';
                      if (selected) {
                        if (!nextRoles.contains(code)) nextRoles.add(code);
                      } else {
                        nextRoles.remove(code);
                      }
                      final nextStaff = staffInRoles(staff, nextRoles);
                      _emit(
                        targetRoles: nextRoles,
                        targetUserIds: nextStaff.map((s) => s['id'] as String).toList(),
                      );
                    },
                  ),
              ],
            ),
            if (widget.targetRoles.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              if (matching.isEmpty)
                Text(l10n.communicationCenterNoStaffInRoles)
              else
                _RecipientCheckboxList(
                  title: l10n.communicationCenterStaffInSelectedRoles(matching.length),
                  people: matching,
                  selectedIds: widget.targetUserIds,
                  searchHint: l10n.search,
                  subtitleFor: (person) => person['primaryRole'] as String? ?? '',
                  onChanged: (ids) => _emit(targetUserIds: ids),
                  onSearchChanged: (v) => setState(() => _search = v),
                  searchQuery: _search,
                ),
            ],
          ],
        );
      case 'INDIVIDUAL':
        final isStaff = widget.audienceType == 'STAFF';
        final people = (isStaff ? data['staff'] : data['parents'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        return _RecipientCheckboxList(
          people: people,
          selectedIds: widget.targetUserIds,
          searchHint: l10n.search,
          subtitleFor: (person) => isStaff
              ? person['primaryRole'] as String? ?? ''
              : '${person['childrenCount'] ?? 0} ${l10n.communicationCenterLinkedChildren}',
          onChanged: (ids) => _emit(targetUserIds: ids),
          onSearchChanged: (v) => setState(() => _search = v),
          searchQuery: _search,
          emptyLabel: l10n.communicationCenterNoRecipientsFound,
        );
      case 'CLASS':
        final parents = (data['parents'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        final classes = (data['classes'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (classes.isNotEmpty)
              DropdownButtonFormField<String>(
                key: ValueKey('class-pick-${widget.targetClassName}-${widget.targetStreamName}'),
                initialValue: classes
                    .map((c) => '${c['className']}|${c['streamName'] ?? ''}')
                    .where((k) => k == '${widget.targetClassName}|${widget.targetStreamName ?? ''}')
                    .firstOrNull,
                decoration: InputDecoration(
                  labelText: l10n.communicationCenterClassBatch,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final c in classes)
                    DropdownMenuItem(
                      value: '${c['className']}|${c['streamName'] ?? ''}',
                      child: Text(c['label'] as String? ?? '${c['className']} ${c['streamName']}'),
                    ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  final parts = v.split('|');
                  final className = parts[0];
                  final streamName = parts.length > 1 ? parts[1] : '';
                  final inClass = parentsInClass(parents, className, streamName);
                  _emit(
                    targetClassName: className,
                    targetStreamName: streamName,
                    targetUserIds: inClass.map((p) => p['id'] as String).toList(),
                  );
                },
              )
            else ...[
              AcademicClassDropdown(
                value: widget.targetClassName,
                onChanged: (v) {
                  if (v == null) return;
                  final stream = widget.targetStreamName ?? '';
                  final inClass = parentsInClass(parents, v, stream);
                  _emit(
                    targetClassName: v,
                    targetUserIds: inClass.map((p) => p['id'] as String).toList(),
                  );
                },
                label: l10n.hmClass,
              ),
              const SizedBox(height: AppSpacing.sm),
              AcademicStreamsDropdown(
                value: widget.targetStreamName,
                onChanged: (v) {
                  final cls = widget.targetClassName ?? '';
                  if (cls.isEmpty || v == null) {
                    _emit(targetStreamName: v);
                    return;
                  }
                  final inClass = parentsInClass(parents, cls, v);
                  _emit(
                    targetStreamName: v,
                    targetUserIds: inClass.map((p) => p['id'] as String).toList(),
                  );
                },
              ),
            ],
            if ((widget.targetClassName ?? '').isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Builder(
                builder: (context) {
                  final inClass = parentsInClass(
                    parents,
                    widget.targetClassName!,
                    widget.targetStreamName ?? '',
                  );
                  if (inClass.isEmpty) return Text(l10n.communicationCenterNoRecipientsFound);
                  return _RecipientCheckboxList(
                    title: l10n.communicationCenterParentsInClass(inClass.length),
                    people: inClass,
                    selectedIds: widget.targetUserIds,
                    searchHint: l10n.search,
                    subtitleFor: (person) =>
                        '${person['childrenCount'] ?? 0} ${l10n.communicationCenterLinkedChildren}',
                    onChanged: (ids) => _emit(targetUserIds: ids),
                    onSearchChanged: (v) => setState(() => _search = v),
                    searchQuery: _search,
                  );
                },
              ),
            ],
          ],
        );
      default:
        return Text(
          widget.audienceType == 'STAFF' ? l10n.communicationCenterAllStaffHint : l10n.communicationCenterAllParentsHint,
          style: Theme.of(context).textTheme.bodySmall,
        );
    }
  }
}

class _RecipientCheckboxList extends StatelessWidget {
  const _RecipientCheckboxList({
    required this.people,
    required this.selectedIds,
    required this.searchHint,
    required this.subtitleFor,
    required this.onChanged,
    required this.onSearchChanged,
    required this.searchQuery,
    this.title,
    this.emptyLabel,
  });

  final List<Map<String, dynamic>> people;
  final List<String> selectedIds;
  final String searchHint;
  final String Function(Map<String, dynamic> person) subtitleFor;
  final ValueChanged<List<String>> onChanged;
  final ValueChanged<String> onSearchChanged;
  final String searchQuery;
  final String? title;
  final String? emptyLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filtered = people.where((p) {
      if (searchQuery.trim().isEmpty) return true;
      final q = searchQuery.toLowerCase();
      return (p['fullName'] as String? ?? '').toLowerCase().contains(q) ||
          (p['email'] as String? ?? '').toLowerCase().contains(q);
    }).toList();
    final filteredIds = filtered.map((p) => p['id'] as String).toList();
    final allFilteredSelected =
        filteredIds.isNotEmpty && filteredIds.every((id) => selectedIds.contains(id));
    final someFilteredSelected = filteredIds.any((id) => selectedIds.contains(id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Text(title!, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
        ],
        TextField(
          decoration: InputDecoration(
            labelText: searchHint,
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
          ),
          onChanged: onSearchChanged,
        ),
        const SizedBox(height: AppSpacing.sm),
        if (filtered.isEmpty)
          Text(emptyLabel ?? l10n.communicationCenterNoRecipientsFound)
        else ...[
          CheckboxListTile(
            value: allFilteredSelected ? true : (someFilteredSelected ? null : false),
            tristate: true,
            onChanged: (checked) {
              if (checked == true) {
                final next = {...selectedIds, ...filteredIds}.toList();
                onChanged(next);
              } else {
                final next = selectedIds.where((id) => !filteredIds.contains(id)).toList();
                onChanged(next);
              }
            },
            title: Text(l10n.communicationCenterSelectAll(filtered.length)),
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final person = filtered[index];
                final id = person['id'] as String? ?? '';
                return CheckboxListTile(
                  value: selectedIds.contains(id),
                  onChanged: (checked) {
                    final next = List<String>.from(selectedIds);
                    if (checked == true) {
                      if (!next.contains(id)) next.add(id);
                    } else {
                      next.remove(id);
                    }
                    onChanged(next);
                  },
                  title: Text(person['fullName'] as String? ?? person['email'] as String? ?? id),
                  subtitle: Text(subtitleFor(person)),
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

List<Map<String, dynamic>> staffInRoles(List<Map<String, dynamic>> staff, List<String> roleCodes) {
  if (roleCodes.isEmpty) return [];
  final roles = roleCodes.map((e) => e.toLowerCase()).toSet();
  return staff.where((u) {
    final primary = (u['primaryRole'] as String? ?? '').toLowerCase();
    final allRoles = (u['roles'] as List<dynamic>? ?? []).map((e) => e.toString().toLowerCase());
    return roles.contains(primary) || allRoles.any(roles.contains);
  }).toList();
}

List<Map<String, dynamic>> parentsInClass(
  List<Map<String, dynamic>> parents,
  String className,
  String streamName,
) {
  final stream = streamName.trim();
  return parents.where((p) {
    final classes = (p['childrenClasses'] as List<dynamic>? ?? []);
    return classes.any((c) {
      final parts = c.toString().split('|');
      if (parts.isEmpty) return false;
      final matchClass = parts[0] == className;
      if (stream.isEmpty) return matchClass;
      return matchClass && parts.length > 1 && parts[1] == stream;
    });
  }).toList();
}

/// Builds the API payload for audience targeting.
Map<String, dynamic> messageAudiencePayload({
  required String audienceType,
  required String targetScope,
  required List<String> targetRoles,
  required List<String> targetUserIds,
  String? targetClassName,
  String? targetStreamName,
}) {
  return {
    'audienceType': audienceType,
    'targetScope': targetScope,
    if (targetRoles.isNotEmpty) 'targetRoles': targetRoles,
    if (targetUserIds.isNotEmpty) 'targetUserIds': targetUserIds,
    if (targetClassName != null && targetClassName.isNotEmpty) 'targetClassName': targetClassName,
    if (targetStreamName != null && targetStreamName.isNotEmpty) 'targetStreamName': targetStreamName,
  };
}

/// Converts UI state into the payload the server expects (all-in-role/class vs individuals).
Map<String, dynamic> resolveOutgoingAudiencePayload({
  required String audienceType,
  required String targetScope,
  required List<String> targetRoles,
  required List<String> targetUserIds,
  String? targetClassName,
  String? targetStreamName,
  Map<String, dynamic>? audienceOptions,
}) {
  final staff = (audienceOptions?['staff'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  final parents = (audienceOptions?['parents'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

  if (targetScope == 'ROLE' && audienceType == 'STAFF' && targetRoles.isNotEmpty) {
    final allInRoles = staffInRoles(staff, targetRoles);
    final allIds = allInRoles.map((s) => s['id'] as String).toSet();
    final selected = targetUserIds.toSet();
    if (selected.isNotEmpty &&
        selected.length == allIds.length &&
        allIds.containsAll(selected)) {
      return messageAudiencePayload(
        audienceType: audienceType,
        targetScope: 'ROLE',
        targetRoles: targetRoles,
        targetUserIds: const [],
      );
    }
    return messageAudiencePayload(
      audienceType: audienceType,
      targetScope: 'INDIVIDUAL',
      targetRoles: const [],
      targetUserIds: targetUserIds,
    );
  }

  if (targetScope == 'CLASS' &&
      audienceType == 'PARENT' &&
      (targetClassName ?? '').isNotEmpty &&
      targetUserIds.isNotEmpty) {
    final allInClass = parentsInClass(parents, targetClassName!, targetStreamName ?? '');
    final allIds = allInClass.map((p) => p['id'] as String).toSet();
    final selected = targetUserIds.toSet();
    if (selected.length == allIds.length && allIds.containsAll(selected)) {
      return messageAudiencePayload(
        audienceType: audienceType,
        targetScope: 'CLASS',
        targetRoles: const [],
        targetUserIds: const [],
        targetClassName: targetClassName,
        targetStreamName: targetStreamName,
      );
    }
    return messageAudiencePayload(
      audienceType: audienceType,
      targetScope: 'INDIVIDUAL',
      targetRoles: const [],
      targetUserIds: targetUserIds,
    );
  }

  return messageAudiencePayload(
    audienceType: audienceType,
    targetScope: targetScope,
    targetRoles: targetRoles,
    targetUserIds: targetUserIds,
    targetClassName: targetClassName,
    targetStreamName: targetStreamName,
  );
}

String? validateMessageAudience({
  required String audienceType,
  required String targetScope,
  required List<String> targetRoles,
  required List<String> targetUserIds,
  String? targetClassName,
  Map<String, dynamic>? audienceOptions,
}) {
  if (audienceType == 'BOTH') return null;
  if (targetScope == 'ROLE') {
    if (targetRoles.isEmpty) return 'Select at least one role';
    if (targetUserIds.isEmpty) return 'Select at least one staff member';
    return null;
  }
  if (targetScope == 'INDIVIDUAL' && targetUserIds.isEmpty) return 'Select at least one recipient';
  if (targetScope == 'CLASS') {
    if ((targetClassName ?? '').trim().isEmpty) return 'Select a class';
    if (targetUserIds.isEmpty) return 'Select at least one parent';
  }
  return null;
}
