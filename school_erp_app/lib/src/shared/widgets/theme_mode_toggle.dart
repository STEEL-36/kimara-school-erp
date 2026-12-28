import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/theme/theme_mode_provider.dart';

class ThemeModeToggle extends ConsumerWidget {
  const ThemeModeToggle({super.key, this.iconOnly = true, this.iconColor});

  final bool iconOnly;
  final Color? iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);

    final l10n = context.l10n;
    final (icon, label) = switch (mode) {
      ThemeMode.dark => (Icons.dark_mode_outlined, l10n.themeDark),
      ThemeMode.light => (Icons.light_mode_outlined, l10n.themeLight),
      _ => (Icons.brightness_auto_outlined, l10n.themeSystem),
    };

    void cycle() => ref.read(themeModeProvider.notifier).cycle();

    if (iconOnly) {
      return IconButton(
        tooltip: l10n.themeTooltip(label),
        onPressed: cycle,
        icon: Icon(icon, color: iconColor),
      );
    }

    return TextButton.icon(
      onPressed: cycle,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}
