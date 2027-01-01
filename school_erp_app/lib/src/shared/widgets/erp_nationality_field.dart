import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/utils/world_countries.dart';
import 'package:school_erp_app/src/shared/widgets/erp_country_flag_label.dart';
import 'package:school_erp_app/src/shared/widgets/erp_world_country_picker_dialog.dart';

export 'package:school_erp_app/src/shared/utils/nationalities.dart';

/// Nationality dropdown — all world countries with vector symbols + optional Other.
class ErpNationalityField extends StatelessWidget {
  const ErpNationalityField({
    super.key,
    required this.selected,
    required this.otherController,
    required this.onSelectedChanged,
    this.label = 'Nationality',
    this.useOutlineBorder = false,
  });

  final String selected;
  final TextEditingController otherController;
  final ValueChanged<String?> onSelectedChanged;
  final String label;
  final bool useOutlineBorder;

  Future<void> _openPicker(BuildContext context) async {
    final current = worldCountryByName(selected);
    final result = await showWorldCountryPickerDialog(
      context,
      selected: current,
      includeOther: true,
      title: label,
    );
    if (result == null || !context.mounted) return;
    if (result == nationalityOtherOption) {
      onSelectedChanged(nationalityOtherOption);
    } else if (result is WorldCountry) {
      onSelectedChanged(result.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isOther = selected == nationalityOtherOption;
    final display = isOther
        ? 'Other'
        : (worldCountryByName(selected)?.name ?? selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ErpCountryDropdownField(
          label: label,
          value: display,
          isoCode: nationalityIsoCode(selected),
          isOther: isOther,
          useOutlineBorder: useOutlineBorder,
          onTap: () => _openPicker(context),
        ),
        if (isOther) ...[
          const SizedBox(height: 12),
          TextField(
            controller: otherController,
            decoration: InputDecoration(
              labelText: context.l10n.specifyNationality,
              prefixIcon: const Padding(
                padding: EdgeInsets.only(left: 10, right: 6),
                child: Center(
                  widthFactor: 1,
                  child: ErpCountrySymbol(isOther: true, compact: true),
                ),
              ),
              border: useOutlineBorder ? const OutlineInputBorder() : null,
            ),
          ),
        ],
      ],
    );
  }
}
