import 'package:flutter/material.dart';
import 'package:school_erp_app/src/shared/utils/world_countries.dart';
import 'package:school_erp_app/src/shared/widgets/erp_country_flag_label.dart';

/// Opens a searchable country list (dropdown-style dialog).
///
/// Returns [WorldCountry], [nationalityOtherOption] when [includeOther] is true,
/// or null if cancelled.
Future<Object?> showWorldCountryPickerDialog(
  BuildContext context, {
  WorldCountry? selected,
  bool showDialCode = false,
  bool includeOther = false,
  String title = 'Select country',
}) {
  return showDialog<Object?>(
    context: context,
    builder: (ctx) => _WorldCountryPickerDialog(
      selected: selected,
      showDialCode: showDialCode,
      includeOther: includeOther,
      title: title,
    ),
  );
}

/// Tappable field that opens [showWorldCountryPickerDialog] (dropdown appearance).
class ErpCountryDropdownField extends StatelessWidget {
  const ErpCountryDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.flagEmoji,
    required this.onTap,
    this.useOutlineBorder = false,
  });

  final String label;
  final String value;
  final String flagEmoji;
  final VoidCallback onTap;
  final bool useOutlineBorder;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Center(
              widthFactor: 1,
              child: Text(flagEmoji, style: const TextStyle(fontSize: 22, height: 1)),
            ),
          ),
          suffixIcon: const Icon(Icons.arrow_drop_down),
          border: useOutlineBorder ? const OutlineInputBorder() : null,
        ),
        child: Text(
          value,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }
}

class _WorldCountryPickerDialog extends StatefulWidget {
  const _WorldCountryPickerDialog({
    required this.selected,
    required this.showDialCode,
    required this.includeOther,
    required this.title,
  });

  final WorldCountry? selected;
  final bool showDialCode;
  final bool includeOther;
  final String title;

  @override
  State<_WorldCountryPickerDialog> createState() => _WorldCountryPickerDialogState();
}

class _WorldCountryPickerDialogState extends State<_WorldCountryPickerDialog> {
  final _search = TextEditingController();
  List<WorldCountry> _filtered = worldCountries;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _filter(String query) {
    setState(() => _filtered = searchWorldCountries(query));
  }

  String _label(WorldCountry c) =>
      widget.showDialCode ? '${c.dialCode} ${c.name}' : c.name;

  @override
  Widget build(BuildContext context) {
    final selectedIso = widget.selected?.iso;

    return AlertDialog(
      title: Text(widget.title),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: [
            TextField(
              controller: _search,
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Search country…',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: _filter,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: _filtered.length + (widget.includeOther ? 1 : 0),
                itemBuilder: (context, index) {
                  if (widget.includeOther && index == _filtered.length) {
                    return ListTile(
                      leading: const Text('🌐', style: TextStyle(fontSize: 22)),
                      title: const Text('Other'),
                      onTap: () => Navigator.pop(context, nationalityOtherOption),
                    );
                  }
                  final c = _filtered[index];
                  final isSelected = c.iso == selectedIso;
                  return ListTile(
                    dense: true,
                    selected: isSelected,
                    leading: Text(c.flagEmoji, style: const TextStyle(fontSize: 22)),
                    title: ErpCountryFlagLabel(
                      flagEmoji: c.flagEmoji,
                      label: _label(c),
                      spacing: 6,
                    ),
                    onTap: () => Navigator.pop(context, c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      ],
    );
  }
}
