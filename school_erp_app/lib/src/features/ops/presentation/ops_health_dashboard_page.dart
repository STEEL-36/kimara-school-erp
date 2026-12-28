import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

final _opsHealthProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final dio = ref.watch(baseDioProvider);
  final live = await dio.get<Map<String, dynamic>>('/health/live');
  final ready = await dio.get<Map<String, dynamic>>('/health/ready');
  String? metrics;
  try {
    final m = await dio.get<String>('/metrics', options: Options(responseType: ResponseType.plain));
    metrics = m.data;
  } catch (_) {}
  return {'live': live.data, 'ready': ready.data, 'metrics': metrics};
});

/// Production monitoring — health + metrics using existing endpoints.
class OpsHealthDashboardPage extends ConsumerWidget {
  const OpsHealthDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(_opsHealthProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: l10n.opsServiceHealthTitle,
      subtitle: l10n.opsServiceHealthSubtitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Text(l10n.opsHealthCheckFailed('$e')),
        data: (data) => ListView(
          children: [
            ErpSectionCard(
              title: l10n.opsLiveness,
              child: Text('${data['live']}'),
            ),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(
              title: l10n.opsReadinessAndDatabase,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${data['ready']}'),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.opsMysqlStatus('${(data['ready'] as Map?)?['checks']?['mysql'] ?? 'n/a'}'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            ErpSectionCard(
              title: l10n.opsPrometheusMetricsSample,
              child: SelectableText(
                (data['metrics'] as String? ?? l10n.opsMetricsUnavailable).split('\n').take(20).join('\n'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
