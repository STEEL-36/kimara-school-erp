import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/notification_center_drawer.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

/// Mobile notification screen — reuses communication center inbox data.
class NotificationCenterPage extends StatelessWidget {
  const NotificationCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ErpPageScaffold(
      title: context.l10n.notificationsTitle,
      subtitle: context.l10n.notificationsSubtitle,
      showBack: true,
      scrollBody: false,
      child: const NotificationCenterPanel(),
    );
  }
}
