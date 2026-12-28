import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';

/// Stream picker backed by `/api/v1/academics/streams` with static fallback.
class AcademicStreamsDropdown extends ConsumerStatefulWidget {
  const AcademicStreamsDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.validator,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final String? label;
  final String? Function(String?)? validator;

  @override
  ConsumerState<AcademicStreamsDropdown> createState() => _AcademicStreamsDropdownState();
}

class _AcademicStreamsDropdownState extends ConsumerState<AcademicStreamsDropdown> {
  String? _lastAutoSelected;

  void _maybeAutoSelect(String? selected) {
    if (selected == null || selected == widget.value || selected == _lastAutoSelected) return;
    _lastAutoSelected = selected;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.value == selected) return;
      widget.onChanged(selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labelText = widget.label ?? l10n.streamLabel;
    final streamsAsync = ref.watch(academicStreamsProvider);
    return streamsAsync.when(
      loading: () => InputDecorator(
        decoration: InputDecoration(labelText: labelText),
        child: Row(
          children: [
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 12),
            Text(l10n.amLoadingStreams, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
      error: (_, __) {
        const streams = AdmissionOptions.streams;
        final selected = widget.value != null && streams.contains(widget.value) ? widget.value : streams.firstOrNull;
        if (widget.value == null || (widget.value != null && !streams.contains(widget.value))) {
          _maybeAutoSelect(selected);
        }
        return DropdownButtonFormField<String>(
          key: ValueKey('streams-fallback-$selected'),
          value: selected,
          decoration: InputDecoration(labelText: labelText, helperText: l10n.amUsingDefaultStreams),
          items: streams.map((s) => DropdownMenuItem(value: s, child: Text(l10n.streamWithCode(s)))).toList(),
          onChanged: widget.onChanged,
          validator: widget.validator,
        );
      },
      data: (streams) {
        final options = streams.isEmpty ? AdmissionOptions.streams : streams;
        final selected = widget.value != null && options.contains(widget.value)
            ? widget.value
            : options.firstOrNull;
        if (widget.value == null || (widget.value != null && !options.contains(widget.value))) {
          _maybeAutoSelect(selected);
        }
        return DropdownButtonFormField<String>(
          key: ValueKey('streams-$selected-${options.length}'),
          value: selected,
          decoration: InputDecoration(labelText: labelText),
          items: options.map((s) => DropdownMenuItem(value: s, child: Text(l10n.streamWithCode(s)))).toList(),
          onChanged: widget.onChanged,
          validator: widget.validator,
        );
      },
    );
  }
}
