import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/nav_label_l10n.dart';
import 'package:school_erp_app/src/shared/presentation/generic_api_list_screen.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

/// Loads live API data when an endpoint is provided; otherwise shows a neutral empty state.
class RestoringModulePage extends StatelessWidget {
  const RestoringModulePage({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.endpoint,
  });

  final String title;
  final String? subtitle;
  final bool showBack;
  final String? endpoint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localizedTitle = localizedNavLabel(l10n, title);
    final localizedSubtitle = subtitle != null ? localizedNavLabel(l10n, subtitle!) : null;
    if (endpoint != null && endpoint!.isNotEmpty) {
      return GenericApiListScreen(
        title: localizedTitle,
        subtitle: localizedSubtitle,
        showBack: showBack,
        endpoint: endpoint!,
      );
    }
    return ErpPageScaffold(
      title: localizedTitle,
      subtitle: localizedSubtitle,
      showBack: showBack,
      child: ErpEmptyState(
        title: localizedTitle,
        message: localizedSubtitle ?? l10n.openFromModuleMenu,
        icon: Icons.folder_open_outlined,
      ),
    );
  }
}
