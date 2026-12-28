import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/services/offline/offline_sync_service.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Dedicated Official NECTA Results & National Exam Analytics page for
/// Administration, Headmaster, Academic Master, and Academic Staff (separate from internal exams).
class NectaResultsPage extends ConsumerStatefulWidget {
  const NectaResultsPage({super.key});

  @override
  ConsumerState<NectaResultsPage> createState() => _NectaResultsPageState();
}

class _NectaResultsPageState extends ConsumerState<NectaResultsPage> {
  bool _loading = true;
  String _level = 'CSEE';
  String? _status;
  List<dynamic> _configs = const [];
  List<dynamic> _candidates = const [];
  List<dynamic> _results = const [];
  Map<String, dynamic> _analytics = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<Map<String, dynamic>> _safeGet(Dio dio, String path) async {
    try {
      final res = await dio.get<Map<String, dynamic>>(path);
      return res.data ?? const {};
    } catch (_) {
      return const {};
    }
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final dio = ref.read(dioProvider);
    final res = await Future.wait([
      _safeGet(dio, '/api/v1/academics/necta/config'),
      _safeGet(dio, '/api/v1/academics/necta/candidates?examLevel=$_level'),
      _safeGet(dio, '/api/v1/academics/necta/results'),
      _safeGet(dio, '/api/v1/academics/necta/analytics?examLevel=$_level'),
    ]);
    if (!mounted) return;
    setState(() {
      _configs = (res[0]['items'] as List<dynamic>?) ?? const [];
      _candidates = (res[1]['items'] as List<dynamic>?) ?? const [];
      _results = (res[2]['items'] as List<dynamic>?) ?? const [];
      _analytics = res[3];
      _loading = false;
    });
  }

  Future<void> _promptTwo({
    required String title,
    required String label1,
    required String label2,
    String initial1 = '',
    String initial2 = '',
    required Future<void> Function(String v1, String v2) onSubmit,
  }) async {
    final c1 = TextEditingController(text: initial1);
    final c2 = TextEditingController(text: initial2);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: c1, decoration: InputDecoration(labelText: label1)),
            const SizedBox(height: 10),
            TextField(controller: c2, decoration: InputDecoration(labelText: label2)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Submit')),
        ],
      ),
    );
    if (ok == true) await onSubmit(c1.text.trim(), c2.text.trim());
    c1.dispose();
    c2.dispose();
  }

  Future<void> _post(String path, Map<String, dynamic> body, String label) async {
    try {
      final res = await ref.read(offlineSyncServiceProvider).sendOrQueue(
            method: 'POST',
            path: path,
            data: body,
          );
      if (!mounted) return;
      setState(() => _status = res.queued ? '$label queued offline.' : '$label saved.');
      if (!res.queued) await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final roles = ref.watch(authSessionProvider)?.roles ?? const <UserRole>{};
    final canManageNecta = roles.any((r) => const {
          UserRole.superAdmin,
          UserRole.administration,
          UserRole.headmaster,
          UserRole.headmasterLower,
          UserRole.headmasterSecondary,
          UserRole.academicMaster,
          UserRole.academicMasterLower,
          UserRole.academicMasterSecondary,
          UserRole.academicStaff,
        }.contains(r));

    final activeCfg = _configs
        .whereType<Map>()
        .where((c) => '${c['examLevel'] ?? ''}'.toUpperCase() == _level)
        .firstOrNull;
    final defaultCenter = '${activeCfg?['centerNumber'] ?? ''}';
    final divCounts = (_analytics['divisionCounts'] as Map?)?.cast<String, dynamic>() ?? const {};
    final subjGpa = (_analytics['subjectAveragePoints'] as Map?)?.cast<String, dynamic>() ?? const {};
    final levelResults = _results
        .where((r) => '${r['examLevel'] ?? r['exam_level'] ?? 'CSEE'}'.toUpperCase() == _level)
        .toList();

    return ErpPageScaffold(
      title: 'Official NECTA Results',
      subtitle: 'National Examination Council of Tanzania results & center records (separate from school exams)',
      showBack: true,
      scrollBody: false,
      actions: [
        IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
      ],
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                if (_status != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Material(
                      color: AppColors.seed.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Text(_status!, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('National Exam:', style: TextStyle(fontWeight: FontWeight.w600)),
                    for (final lvl in const ['SFNA', 'PSLE', 'FTNA', 'CSEE', 'ACSEE'])
                      ChoiceChip(
                        label: Text(lvl),
                        selected: _level == lvl,
                        onSelected: (_) {
                          setState(() => _level = lvl);
                          _load();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (activeCfg != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Text(
                      'Center: ${activeCfg['centerNumber']} · ${activeCfg['centerName']} (${activeCfg['academicYear'] ?? ''})',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                if (canManageNecta) ...[
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _promptTwo(
                          title: 'Configure $_level Center',
                          label1: 'Center Number (e.g. S0101)',
                          label2: 'Center Name',
                          initial1: defaultCenter,
                          initial2: '${activeCfg?['centerName'] ?? ''}',
                          onSubmit: (cNo, cName) => _post(
                            '/api/v1/academics/necta/config',
                            {'examLevel': _level, 'centerNumber': cNo, 'centerName': cName},
                            'NECTA config',
                          ),
                        ),
                        icon: const Icon(Icons.settings_outlined),
                        label: const Text('Center Config'),
                      ),
                      FilledButton.icon(
                        onPressed: () => _promptTwo(
                          title: 'Sync Class Students & CA to $_level',
                          label1: 'Class Name (blank = all school students)',
                          label2: 'Center Number',
                          initial2: defaultCenter,
                          onSubmit: (cls, cNo) => _post(
                            '/api/v1/academics/necta/candidates/sync-class',
                            {'examLevel': _level, 'className': cls, 'centerNumber': cNo},
                            'Class sync & CA',
                          ),
                        ),
                        icon: const Icon(Icons.sync_alt),
                        label: const Text('Sync Class & CA'),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: () => _promptTwo(
                          title: 'Import $_level Result (Auto-Division)',
                          label1: 'Candidate Number (e.g. S0101-0001)',
                          label2: 'Grades (e.g. CIV:B, HIST:A, GEO:B, KISW:A, ENGL:C, BIO:B, MATH:A)',
                          initial1: defaultCenter.isNotEmpty ? '$defaultCenter-' : '',
                          onSubmit: (candNo, raw) {
                            final hasColons = raw.contains(':') || raw.contains('=');
                            return _post(
                              '/api/v1/academics/necta/results/import',
                              {
                                'items': [
                                  {
                                    'examLevel': _level,
                                    'candidateNumber': candNo,
                                    if (hasColons) 'gradesText': raw else 'division': raw,
                                  },
                                ],
                              },
                              'NECTA result',
                            );
                          },
                        ),
                        icon: const Icon(Icons.upload_file_outlined),
                        label: const Text('Import Result'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final ctrl = TextEditingController();
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text('Bulk Import $_level Published Sheet'),
                              content: SizedBox(
                                width: 520,
                                child: TextField(
                                  controller: ctrl,
                                  maxLines: 8,
                                  decoration: const InputDecoration(
                                    labelText: 'Paste published NECTA HTML table rows or CSV lines',
                                    hintText: "S0101/0010, CIV - 'B' HIST - 'A' GEO - 'B' KISW - 'A' ENGL - 'C' BIO - 'B' MATH - 'A'",
                                  ),
                                ),
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Import Sheet')),
                              ],
                            ),
                          );
                          if (ok == true && ctrl.text.trim().isNotEmpty) {
                            await _post(
                              '/api/v1/academics/necta/results/import',
                              {'examLevel': _level, 'rawText': ctrl.text.trim()},
                              'Bulk NECTA sheet',
                            );
                          }
                          ctrl.dispose();
                        },
                        icon: const Icon(Icons.playlist_add_outlined),
                        label: const Text('Bulk Paste Sheet'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () async {
                          final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
                                '/api/v1/academics/necta/export?examLevel=$_level&type=registration&format=excel',
                              );
                          final b64 = res.data?['contentBase64'] as String? ?? '';
                          if (!mounted) return;
                          setState(() => _status = 'Exported ${res.data?['fileName'] ?? 'necta.xlsx'} (${base64Decode(b64).length} bytes).');
                        },
                        icon: const Icon(Icons.download_outlined),
                        label: const Text('Export Reg XLSX'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                ErpSectionCard(
                  title: '$_level School Performance Summary',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Registered: ${_analytics['registeredCandidates'] ?? _candidates.length} · '
                        'Published: ${_analytics['resultsPublished'] ?? levelResults.length} · '
                        'Pass Rate: ${_analytics['passRatePct'] ?? 0}%',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          for (final e in divCounts.entries)
                            Chip(label: Text('Div ${e.key}: ${e.value}')),
                        ],
                      ),
                      if (subjGpa.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Subject Mean Points: ${subjGpa.entries.map((e) => '${e.key}: ${e.value}').join(' · ')}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ErpSectionCard(
                  title: 'Official $_level Results (${levelResults.length})',
                  child: levelResults.isEmpty
                      ? const Text('No official NECTA results published for this level yet.')
                      : Column(
                          children: levelResults.map((r) {
                            final g = r['grades'] is Map ? (r['grades'] as Map) : const {};
                            final gradesStr = g.isEmpty
                                ? ''
                                : '\nSubjects: ${g.entries.map((e) => '${e.key}:${e.value}').join(' · ')}';
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                child: Text('${r['division'] ?? '—'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              ),
                              title: Text('${r['candidateNumber'] ?? ''} ${r['fullName'] != null ? '· ${r['fullName']}' : ''}'),
                              subtitle: Text('$_level · Division ${r['division'] ?? '—'} · Points: ${r['points'] ?? '—'}$gradesStr'),
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: AppSpacing.md),
                ErpSectionCard(
                  title: 'Registered $_level Candidates (${_candidates.length})',
                  child: _candidates.isEmpty
                      ? const Text('No candidates registered for this level yet.')
                      : Column(
                          children: _candidates
                              .map((c) => ListTile(
                                    dense: true,
                                    title: Text('${c['candidateNumber'] ?? ''} · ${c['fullName'] ?? ''}'),
                                    subtitle: Text('PReM: ${c['premNumber'] ?? '—'} · Status: ${c['status'] ?? 'REGISTERED'}'),
                                  ))
                              .toList(),
                        ),
                ),
              ],
            ),
    );
  }
}
