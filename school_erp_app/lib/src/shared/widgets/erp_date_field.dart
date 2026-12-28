import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Date input that opens a calendar picker. Stores ISO date (`yyyy-MM-dd`) in [controller].
class ErpDateField extends StatefulWidget {
  const ErpDateField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.firstDate,
    this.lastDate,
    this.initialDate,
    this.useOutlineBorder = false,
    this.hintText = 'Select date',
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateTime? initialDate;
  final bool useOutlineBorder;
  final String hintText;

  @override
  State<ErpDateField> createState() => _ErpDateFieldState();
}

class _ErpDateFieldState extends State<ErpDateField> {
  static final _displayFormat = DateFormat('dd MMM yyyy');
  static final _isoFormat = DateFormat('yyyy-MM-dd');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _parseController() ?? widget.initialDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: widget.firstDate ?? DateTime(1900),
      lastDate: widget.lastDate ?? DateTime(now.year + 5),
    );
    if (picked != null) {
      widget.controller.text = _isoFormat.format(picked);
      setState(() {});
    }
  }

  DateTime? _parseController() {
    final text = widget.controller.text.trim();
    if (text.isEmpty) return null;
    try {
      return _isoFormat.parseStrict(text);
    } catch (_) {
      try {
        return DateTime.parse(text);
      } catch (_) {
        return null;
      }
    }
  }

  String get _displayText {
    final parsed = _parseController();
    if (parsed == null) return widget.controller.text;
    return _displayFormat.format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final decoration = InputDecoration(
      labelText: widget.label,
      hintText: widget.hintText,
      suffixIcon: IconButton(
        icon: const Icon(Icons.calendar_today_outlined),
        onPressed: _pickDate,
      ),
      border: widget.useOutlineBorder ? const OutlineInputBorder() : null,
    );

    return TextFormField(
      controller: widget.controller,
      readOnly: true,
      onTap: _pickDate,
      decoration: decoration.copyWith(
        hintText: widget.controller.text.isEmpty ? widget.hintText : _displayText,
      ),
      validator: widget.validator,
    );
  }
}
