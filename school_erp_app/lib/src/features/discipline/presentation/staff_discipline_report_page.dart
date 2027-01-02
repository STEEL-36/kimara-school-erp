import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StaffDisciplineReportPage extends ConsumerStatefulWidget {
  const StaffDisciplineReportPage({super.key});

  @override
  ConsumerState<StaffDisciplineReportPage> createState() => _StaffDisciplineReportPageState();
}

class _StaffDisciplineReportPageState extends ConsumerState<StaffDisciplineReportPage> {
  static const _categories = [
    'MISCONDUCT',
    'FIGHTING',
    'TRUANCY',
    'BULLYING',
    'DISRESPECT',
    'VANDALISM',
    'UNIFORM',
    'EXAM_CHEATING',
    'HOSTEL_MISCONDUCT',
    'BUS_MISCONDUCT',
    'SECURITY_BREACH',
    'OTHER',
  ];
  static const _severities = ['LOW', 'MEDIUM', 'HIGH'];

  final _searchCtrl = TextEditingController();
  final _studentNameCtrl = TextEditingController();
  final _classCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _witnessesCtrl = TextEditingController();

  String? _selectedStudentId;
  String _category = _categories.first;
  String _severity = 'MEDIUM';
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  List<Map<String, dynamic>> _students = const [];
  List<Map<String, dynamic>> _myReports = const [];

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _studentNameCtrl.dispose();
    _classCtrl.dispose();
    _descCtrl.dispose();
    _witnessesCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final dio = ref.read(dioProvider);
      final results = await Future.wait([
        dio.get<Map<String, dynamic>>('/api/v1/discipline/staff-reports/students'),
        dio.get<Map<String, dynamic>>('/api/v1/discipline/staff-reports'),
      ]);
      if (!mounted) return;
      setState(() {
        _students = ((results[0].data?['items'] as List?) ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        _myReports = ((results[1].data?['items'] as List?) ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = _errMsg(e);
        _loading = false;
      });
    }
  }

  Future<void> _searchStudents(String q) async {
    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
        '/api/v1/discipline/staff-reports/students',
        queryParameters: {'q': q.trim()},
      );
      if (!mounted) return;
      setState(() {
        _students = ((res.data?['items'] as List?) ?? const []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      });
    } catch (_) {}
  }

  Future<void> _submit() async {
    final name = _studentNameCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (name.isEmpty && (_selectedStudentId ?? '').isEmpty) {
      _showSnack('Select a student or enter the student name.', isError: true);
      return;
    }
    if (desc.isEmpty) {
      _showSnack('Enter a description of the incident.', isError: true);
      return;
    }
    setState(() => _submitting = true);
    try {
      final witnesses = _witnessesCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
        '/api/v1/discipline/staff-reports',
        data: {
          if (_selectedStudentId != null && _selectedStudentId!.isNotEmpty) 'studentId': _selectedStudentId,
          'studentName': name,
          'classLabel': _classCtrl.text.trim(),
          'incidentCategory': _category,
          'severity': _severity,
          'incidentDescription': desc,
          if (witnesses.isNotEmpty) 'witnesses': witnesses,
        },
      );
      if (!mounted) return;
      final caseNo = res.data?['caseNumber'] ?? res.data?['id'] ?? '';
      _studentNameCtrl.clear();
      _classCtrl.clear();
      _descCtrl.clear();
      _witnessesCtrl.clear();
      _selectedStudentId = null;
      _showSnack('Incident submitted to Discipline Office ($caseNo)');
      await _loadInitial();
    } catch (e) {
      _showSnack('Failed to submit report: ${_errMsg(e)}', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _errMsg(Object e) {
    if (e is DioException && e.response?.data is Map) {
      return '${(e.response!.data as Map)['error'] ?? e.message}';
    }
    return '$e';
  }

  void _showSnack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: isError ? AppColors.danger : null, content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ErpPageScaffold(
      title: 'Report Student to Discipline Office',
      subtitle: 'Any staff member can escalate misconduct or behavior incidents directly to the Discipline Officer',
      showBack: true,
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? ErpEmptyState(
                  title: 'Unable to load reporting form',
                  message: _error,
                  icon: Icons.error_outline,
                  action: FilledButton(onPressed: _loadInitial, child: const Text('Retry')),
                )
              : Material(
                  type: MaterialType.transparency,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ErpSectionCard(
                        title: '1. Select Student',
                        subtitle: 'Search enrolled students by name or admission number, or type manually below',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _searchCtrl,
                              decoration: InputDecoration(
                                labelText: 'Search student (name or admission no.)',
                                prefixIcon: const Icon(Icons.search),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.arrow_forward),
                                  onPressed: () => _searchStudents(_searchCtrl.text),
                                ),
                              ),
                              onChanged: _searchStudents,
                            ),
                            if (_students.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.sm,
                                runSpacing: AppSpacing.sm,
                                children: [
                                  for (final s in _students.take(10))
                                    ChoiceChip(
                                      label: Text('${s['fullName']} (${s['classLabel'] ?? s['admissionNo']})'),
                                      selected: _selectedStudentId == s['id'],
                                      onSelected: (_) => setState(() {
                                        _selectedStudentId = s['id']?.toString();
                                        _studentNameCtrl.text = s['fullName']?.toString() ?? '';
                                        _classCtrl.text = s['classLabel']?.toString() ?? '';
                                      }),
                                    ),
                                ],
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            TextField(
                              controller: _studentNameCtrl,
                              decoration: const InputDecoration(labelText: 'Student Full Name'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _classCtrl,
                              decoration: const InputDecoration(labelText: 'Class / Stream (optional)'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpSectionCard(
                        title: '2. Incident Details',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: _category,
                              items: [for (final c in _categories) DropdownMenuItem(value: c, child: Text(c))],
                              onChanged: (v) => setState(() => _category = v ?? _category),
                              decoration: const InputDecoration(labelText: 'Incident Category'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<String>(
                              initialValue: _severity,
                              items: [for (final s in _severities) DropdownMenuItem(value: s, child: Text(s))],
                              onChanged: (v) => setState(() => _severity = v ?? _severity),
                              decoration: const InputDecoration(labelText: 'Severity'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _descCtrl,
                              maxLines: 3,
                              decoration: const InputDecoration(
                                labelText: 'What happened? (Required)',
                                alignLabelWithHint: true,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            TextField(
                              controller: _witnessesCtrl,
                              decoration: const InputDecoration(labelText: 'Witnesses (comma-separated, optional)'),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: FilledButton.icon(
                                onPressed: _submitting ? null : _submit,
                                icon: const Icon(Icons.gavel_outlined),
                                label: Text(_submitting ? 'Submitting...' : 'Submit to Discipline Office'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ErpSectionCard(
                        title: 'My Submitted Discipline Reports (${_myReports.length})',
                        subtitle: 'Cases you escalated to the Discipline Office and their current status',
                        child: _myReports.isEmpty
                            ? const Text('You have not submitted any discipline reports yet.')
                            : Column(
                                children: [
                                  for (final r in _myReports)
                                    ListTile(
                                      dense: true,
                                      title: Text('${r['caseNumber'] ?? r['id']} · ${r['studentName']} (${r['incidentCategory']})'),
                                      subtitle: Text('${r['incidentDate']} · ${r['incidentDescription']}'),
                                      trailing: Chip(label: Text('${r['status'] ?? 'OPEN'}')),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
