import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/utils/phone_country_codes.dart';
import 'package:school_erp_app/src/shared/utils/world_countries.dart';
import 'package:school_erp_app/src/shared/widgets/erp_country_flag_label.dart';
import 'package:school_erp_app/src/shared/widgets/erp_world_country_picker_dialog.dart';

/// Phone input with country dial-code prefix. [controller] stores the full E.164 value.
class ErpPhoneField extends StatefulWidget {
  const ErpPhoneField({
    super.key,
    required this.controller,
    required this.label,
    this.validator,
    this.useOutlineBorder = false,
    this.initialCountryCode,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final bool useOutlineBorder;
  final PhoneCountryCode? initialCountryCode;

  @override
  State<ErpPhoneField> createState() => _ErpPhoneFieldState();
}

class _ErpPhoneFieldState extends State<ErpPhoneField> {
  late WorldCountry _country;
  late final TextEditingController _localController;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    final parsed = parsePhoneNumber(widget.controller.text);
    _country = parsed?.country ?? widget.initialCountryCode ?? defaultPhoneCountryCode;
    _localController = TextEditingController(text: parsed?.local ?? '');
    _localController.addListener(_syncToParent);
    _syncToParent();
  }

  void _syncToParent() {
    if (_syncing) return;
    _syncing = true;
    widget.controller.text = formatPhoneE164(_country, _localController.text);
    _syncing = false;
  }

  Future<void> _openCountryPicker() async {
    final result = await showWorldCountryPickerDialog(
      context,
      selected: _country,
      showDialCode: true,
      title: context.l10n.countryCode,
    );
    if (result is! WorldCountry || !mounted) return;
    setState(() => _country = result);
    _syncToParent();
  }

  @override
  void dispose() {
    _localController.removeListener(_syncToParent);
    _localController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: ErpCountryDropdownField(
            label: context.l10n.countryCode,
            value: '${_country.dialCode} ${_country.name}',
            isoCode: _country.iso,
            useOutlineBorder: widget.useOutlineBorder,
            onTap: _openCountryPicker,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 6,
          child: TextFormField(
            controller: _localController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: context.l10n.phoneHint,
              prefixIcon: Padding(
                padding: const EdgeInsets.only(left: 10, right: 6),
                child: Center(
                  widthFactor: 1,
                  child: ErpCountrySymbol(isoCode: _country.iso, compact: true),
                ),
              ),
              prefixText: '${_country.dialCode} ',
              border: widget.useOutlineBorder ? const OutlineInputBorder() : null,
            ),
            validator: widget.validator == null ? null : (_) => widget.validator!(widget.controller.text),
          ),
        ),
      ],
    );
  }
}
