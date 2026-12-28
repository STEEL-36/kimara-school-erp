import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_nida.dart';

class TanzanianNidaInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = TanzanianNida.digitsOnly(newValue.text);
    final limited = digits.length > TanzanianNida.digitCount
        ? digits.substring(0, TanzanianNida.digitCount)
        : digits;
    final formatted = _formatDigits(limited);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  static String _formatDigits(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 8 || i == 13 || i == 18) buffer.write('-');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}

/// NIDA input with Tanzanian 20-digit formatting (`YYYYMMDD-XXXXX-XXXXX-XX`).
class ErpNidaField extends StatelessWidget {
  const ErpNidaField({
    super.key,
    required this.controller,
    required this.label,
    this.hintText,
    this.helperText,
    this.required = false,
    this.validator,
    this.useOutlineBorder = false,
  });

  final TextEditingController controller;
  final String label;
  final String? hintText;
  final String? helperText;
  final bool required;
  final String? Function(String?)? validator;
  final bool useOutlineBorder;

  @override
  Widget build(BuildContext context) {
    final labelText = required ? '$label *' : label;
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [TanzanianNidaInputFormatter()],
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText ?? TanzanianNida.formattedExample,
        helperText: helperText ?? context.l10n.nidaFormatHint,
        helperMaxLines: 2,
        prefixIcon: const Icon(Icons.badge_outlined),
        border: useOutlineBorder ? const OutlineInputBorder() : null,
      ),
      validator: validator ?? _defaultValidator(context),
    );
  }

  String? Function(String?) _defaultValidator(BuildContext context) {
    return (value) {
      if (required && (value == null || value.trim().isEmpty)) {
        return context.l10n.requiredField;
      }
      if (!TanzanianNida.isValid(value)) {
        return context.l10n.nidaInvalidFormat;
      }
      return null;
    };
  }
}
