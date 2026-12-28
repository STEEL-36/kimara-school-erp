import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/locale_provider.dart';

/// Language switcher for English and Kiswahili.
class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key, this.compact = false, this.iconColor});

  final bool compact;
  final Color? iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = ref.watch(localeProvider);
    final code = locale?.languageCode ?? Localizations.localeOf(context).languageCode;

    if (compact) {
      return PopupMenuButton<String>(
        tooltip: l10n.selectLanguage,
        icon: Icon(Icons.translate_outlined, color: iconColor),
        onSelected: (value) => ref.read(localeProvider.notifier).setLocale(Locale(value)),
        itemBuilder: (_) => [
          _menuItem('en', l10n.languageEnglish, code),
          _menuItem('sw', l10n.languageSwahili, code),
        ],
      );
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: code,
        items: [
          DropdownMenuItem(value: 'en', child: Text(l10n.languageEnglish)),
          DropdownMenuItem(value: 'sw', child: Text(l10n.languageSwahili)),
        ],
        onChanged: (value) {
          if (value != null) ref.read(localeProvider.notifier).setLocale(Locale(value));
        },
      ),
    );
  }

  PopupMenuItem<String> _menuItem(String code, String label, String selected) {
    return PopupMenuItem(
      value: code,
      child: Row(
        children: [
          if (code == selected) const Icon(Icons.check, size: 18) else const SizedBox(width: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
