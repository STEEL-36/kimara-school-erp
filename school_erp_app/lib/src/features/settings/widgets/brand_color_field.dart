import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

const schoolBrandColorPresets = <String>[
  '#2563EB',
  '#059669',
  '#1E3A8A',
  '#7C3AED',
  '#EA580C',
  '#0D9488',
  '#991B1B',
  '#B45309',
  '#DB2777',
  '#4F46E5',
];

Color? parseBrandHexColor(String? hex) {
  if (hex == null || hex.trim().isEmpty) return null;
  var value = hex.replaceAll('#', '').trim();
  if (value.length == 6) value = 'FF$value';
  if (value.length != 8) return null;
  final parsed = int.tryParse(value, radix: 16);
  if (parsed == null) return null;
  return Color(parsed);
}

String normalizeBrandHex(String input) {
  var value = input.trim().toUpperCase();
  if (!value.startsWith('#')) value = '#$value';
  return value;
}

bool isValidBrandHex(String input) => parseBrandHexColor(input) != null;

class BrandColorField extends StatelessWidget {
  const BrandColorField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helperText,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? helperText;

  Future<void> _openPicker(BuildContext context) async {
    final controller = TextEditingController(text: normalizeBrandHex(value));
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(label),
          content: SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, setLocal) {
                final preview = parseBrandHexColor(controller.text);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final hex in schoolBrandColorPresets)
                          InkWell(
                            onTap: () {
                              controller.text = hex;
                              setLocal(() {});
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: parseBrandHexColor(hex),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: controller.text.toUpperCase() == hex
                                      ? Theme.of(context).colorScheme.onSurface
                                      : Theme.of(context).colorScheme.outlineVariant,
                                  width: controller.text.toUpperCase() == hex ? 2 : 1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: controller,
                      decoration: const InputDecoration(
                        labelText: 'Hex code',
                        hintText: '#2563EB',
                        prefixText: ' ',
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[#0-9A-Fa-f]')),
                        LengthLimitingTextInputFormatter(7),
                      ],
                      onChanged: (_) => setLocal(() {}),
                    ),
                    if (preview != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: preview,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          controller.text.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: isValidBrandHex(controller.text)
                  ? () => Navigator.pop(ctx, normalizeBrandHex(controller.text))
                  : null,
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final color = parseBrandHexColor(value);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: helperText != null ? Text(helperText!) : Text(value.toUpperCase()),
      leading: InkWell(
        onTap: () => _openPicker(context),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          ),
          child: color == null ? const Icon(Icons.palette_outlined, size: 20) : null,
        ),
      ),
      trailing: IconButton(
        tooltip: 'Pick color',
        onPressed: () => _openPicker(context),
        icon: const Icon(Icons.edit_outlined),
      ),
      onTap: () => _openPicker(context),
    );
  }
}
