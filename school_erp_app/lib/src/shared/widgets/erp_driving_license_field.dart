import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_driving_license.dart';

class TanzanianDrivingLicenseInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = TanzanianDrivingLicense.digitsOnly(newValue.text);
    final limited = digits.length > 9 ? digits.substring(0, 9) : digits;
    final formatted = limited.isEmpty ? '' : 'DL/TZ/$limited';
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Tanzania driving licence input (`DL/TZ/` + 8 or 9 digits).
class ErpDrivingLicenseField extends StatelessWidget {
  const ErpDrivingLicenseField({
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
      textCapitalization: TextCapitalization.characters,
      inputFormatters: [TanzanianDrivingLicenseInputFormatter()],
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText ?? TanzanianDrivingLicense.formattedExample,
        helperText: helperText ?? context.l10n.drivingLicenseFormatHint,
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
      if (!TanzanianDrivingLicense.isValid(value)) {
        return context.l10n.drivingLicenseInvalidFormat;
      }
      return null;
    };
  }
}
