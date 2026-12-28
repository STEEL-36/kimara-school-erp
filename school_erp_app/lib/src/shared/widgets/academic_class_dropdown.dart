import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';

/// Class picker scoped to the active academic unit (Lower vs Secondary).
class AcademicClassDropdown extends ConsumerStatefulWidget {
  const AcademicClassDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.validator,
    this.allowNull = false,
    this.nullLabel,
    this.isDense = false,
    this.decoration,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final String? label;
  final String? Function(String?)? validator;
  final bool allowNull;
  final String? nullLabel;
  final bool isDense;
  final InputDecoration? decoration;

  @override
  ConsumerState<AcademicClassDropdown> createState() => _AcademicClassDropdownState();
}

class _AcademicClassDropdownState extends ConsumerState<AcademicClassDropdown> {
  String? _lastAutoSelected;

  void _maybeAutoSelect(String? selected) {
    if (widget.allowNull || selected == null || selected == widget.value || selected == _lastAutoSelected) {
      return;
    }
    _lastAutoSelected = selected;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.value == selected) return;
      widget.onChanged(selected);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final labelText = widget.label ?? l10n.hmClass;
    final options = ref.watch(academicClassOptionsProvider);
    final decoration = (widget.decoration ?? InputDecoration(labelText: labelText)).copyWith(
      isDense: widget.isDense ? true : widget.decoration?.isDense,
    );

    if (options.isEmpty) {
      return InputDecorator(
        decoration: decoration,
        child: Text(l10n.admitStudentSelectClass, style: Theme.of(context).textTheme.bodyMedium),
      );
    }

    final selected = widget.value != null && options.contains(widget.value)
        ? widget.value
        : (widget.allowNull ? null : options.firstOrNull);

    if (!widget.allowNull &&
        (widget.value == null || (widget.value != null && !options.contains(widget.value)))) {
      _maybeAutoSelect(selected);
    }

    return DropdownButtonFormField<String?>(
      key: ValueKey('class-${selected ?? 'all'}-${options.length}-${widget.allowNull}'),
      initialValue: selected,
      decoration: decoration,
      items: [
        if (widget.allowNull)
          DropdownMenuItem<String?>(
            value: null,
            child: Text(widget.nullLabel ?? l10n.hmAllClasses),
          ),
        for (final option in options)
          DropdownMenuItem<String?>(value: option, child: Text(option)),
      ],
      onChanged: widget.onChanged,
      validator: widget.validator,
    );
  }
}
