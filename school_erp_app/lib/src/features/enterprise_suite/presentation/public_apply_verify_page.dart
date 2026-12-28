import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

/// Public unauthenticated portal for Online Admission Applications & QR Document Verification.
class PublicApplyAndVerifyPage extends ConsumerStatefulWidget {
  const PublicApplyAndVerifyPage({super.key, this.initialTab = 0, this.initialCode});

  final int initialTab;
  final String? initialCode;

  @override
  ConsumerState<PublicApplyAndVerifyPage> createState() => _PublicApplyAndVerifyPageState();
}

class _PublicApplyAndVerifyPageState extends ConsumerState<PublicApplyAndVerifyPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
  final _nameCtrl = TextEditingController();
  final _classCtrl = TextEditingController(text: 'Standard I');
  final _guardianCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _trackCtrl = TextEditingController();
  late final TextEditingController _verifyCtrl = TextEditingController(text: widget.initialCode ?? '');

  bool _busy = false;
  String? _error;
  Map<String, dynamic>? _submittedApp;
  Map<String, dynamic>? _trackedApp;
  Map<String, dynamic>? _verifiedDoc;

  @override
  void initState() {
    super.initState();
    if ((widget.initialCode ?? '').trim().isNotEmpty && widget.initialTab == 1) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _verifyDoc());
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    _nameCtrl.dispose();
    _classCtrl.dispose();
    _guardianCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _notesCtrl.dispose();
    _trackCtrl.dispose();
    _verifyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (_nameCtrl.text.trim().isEmpty || _guardianCtrl.text.trim().isEmpty || _phoneCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please fill Applicant Name, Guardian Name, and Guardian Phone.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
        '/api/v1/public/admissions/apply',
        data: {
          'applicantName': _nameCtrl.text.trim(),
          'classApplied': _classCtrl.text.trim(),
          'guardianName': _guardianCtrl.text.trim(),
          'guardianPhone': _phoneCtrl.text.trim(),
          'guardianEmail': _emailCtrl.text.trim(),
          'notes': _notesCtrl.text.trim(),
        },
      );
      if (!mounted) return;
      final data = res.data ?? const {};
      setState(() {
        _submittedApp = data;
        _trackCtrl.text = '${data['trackingCode'] ?? ''}';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _error = '${e.response?.data?['error'] ?? e.message ?? 'Submission failed'}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _lookupApplication() async {
    final code = _trackCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
        '/api/v1/public/admissions/status',
        queryParameters: {'code': code},
      );
      if (!mounted) return;
      setState(() => _trackedApp = res.data);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _trackedApp = null;
        _error = '${e.response?.data?['error'] ?? 'Tracking code not found'}';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyDoc() async {
    final code = _verifyCtrl.text.trim();
    if (code.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
        '/api/v1/public/verify-document',
        queryParameters: {'code': code},
      );
      if (!mounted) return;
      setState(() => _verifiedDoc = res.data);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        _verifiedDoc = null;
        _error = '${e.response?.data?['error'] ?? 'Certificate verification failed'}';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Sign In',
          onPressed: () => context.go('/login'),
        ),
        title: const Text('Public Admissions & Certificate Verification'),
        bottom: TabBar(
          controller: _tabs,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.app_registration_outlined), text: 'Online Admission'),
            Tab(icon: Icon(Icons.qr_code_scanner_outlined), text: 'Verify Certificate'),
          ],
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
                  child: Material(
                    color: AppColors.danger.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Row(
                        children: [
                          const Icon(Icons.error_outline, color: AppColors.danger),
                          const SizedBox(width: 8),
                          Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.danger))),
                        ],
                      ),
                    ),
                  ),
                ),
              Expanded(
                child: TabBarView(
                  controller: _tabs,
                  children: [
                    ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Submit New Student Application', style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: AppSpacing.sm),
                                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Applicant Full Name')),
                                const SizedBox(height: AppSpacing.sm),
                                TextField(controller: _classCtrl, decoration: const InputDecoration(labelText: 'Class / Form Applied (e.g. Standard I, Form I)')),
                                const SizedBox(height: AppSpacing.sm),
                                TextField(controller: _guardianCtrl, decoration: const InputDecoration(labelText: 'Parent / Guardian Full Name')),
                                const SizedBox(height: AppSpacing.sm),
                                TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Guardian Phone (+255...)')),
                                const SizedBox(height: AppSpacing.sm),
                                TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'Guardian Email (optional)')),
                                const SizedBox(height: AppSpacing.sm),
                                TextField(controller: _notesCtrl, decoration: const InputDecoration(labelText: 'Previous School / Medical or Boarding Notes')),
                                const SizedBox(height: AppSpacing.md),
                                FilledButton.icon(
                                  onPressed: _busy ? null : _submitApplication,
                                  icon: const Icon(Icons.send_outlined),
                                  label: Text(_busy ? 'Submitting...' : 'Submit Application'),
                                ),
                                if (_submittedApp != null) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  Container(
                                    padding: const EdgeInsets.all(AppSpacing.sm),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      'Application received! Tracking Code: ${_submittedApp!['trackingCode']} · Stage: ${_submittedApp!['stage']}',
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Track Existing Application', style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _trackCtrl,
                                        decoration: const InputDecoration(labelText: 'Tracking Code (e.g. ADM-123456)'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton(onPressed: _busy ? null : _lookupApplication, child: const Text('Check')),
                                  ],
                                ),
                                if (_trackedApp != null) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  ListTile(
                                    leading: Icon(Icons.assignment_turned_in_outlined, color: scheme.primary),
                                    title: Text('${_trackedApp!['applicantName']} · ${_trackedApp!['classApplied']}'),
                                    subtitle: Text(
                                      'Stage: ${_trackedApp!['stage']}'
                                      '${_trackedApp!['interviewAt'] != null ? ' · Interview: ${_trackedApp!['interviewAt']}' : ''}'
                                      '${_trackedApp!['entranceScore'] != null ? ' · Score: ${_trackedApp!['entranceScore']}' : ''}',
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Verify Official School Transcript / Certificate', style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _verifyCtrl,
                                        decoration: const InputDecoration(labelText: 'Verification Code (e.g. CERT-123456)'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    FilledButton.icon(
                                      onPressed: _busy ? null : _verifyDoc,
                                      icon: const Icon(Icons.verified_outlined),
                                      label: const Text('Verify'),
                                    ),
                                  ],
                                ),
                                if (_verifiedDoc != null && _verifiedDoc!['valid'] == true) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  Container(
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    decoration: BoxDecoration(
                                      color: AppColors.success.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.success),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('AUTHENTIC DOCUMENT VERIFIED', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.success)),
                                        const SizedBox(height: 6),
                                        Text('Title: ${_verifiedDoc!['document']?['title'] ?? ''}'),
                                        Text('Student: ${_verifiedDoc!['document']?['studentName'] ?? ''} (${_verifiedDoc!['document']?['studentId'] ?? ''})'),
                                        Text('Type: ${_verifiedDoc!['document']?['documentType'] ?? ''} · Year: ${_verifiedDoc!['document']?['academicYear'] ?? ''}'),
                                        Text('Checksum (SHA-256): ${_verifiedDoc!['document']?['checksum'] ?? ''}', style: const TextStyle(fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
