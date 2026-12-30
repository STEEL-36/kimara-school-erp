import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/services/notifications/realtime_ws_client.dart';
import 'package:school_erp_app/src/services/offline/offline_sync_service.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Unified workspace for Library, LMS/Quizzes, NECTA, Telemetry, and Procurement/GL.
class EnterpriseSuitePage extends ConsumerStatefulWidget {
  const EnterpriseSuitePage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  ConsumerState<EnterpriseSuitePage> createState() => _EnterpriseSuitePageState();
}

class _EnterpriseSuitePageState extends ConsumerState<EnterpriseSuitePage> {
  bool _loading = false;
  String? _status;
  List<dynamic> _books = const [];
  List<dynamic> _loans = const [];
  List<dynamic> _lmsMaterials = const [];
  List<dynamic> _assignments = const [];
  List<dynamic> _quizzes = const [];
  List<dynamic> _virtualSessions = const [];
  List<dynamic> _forumPosts = const [];
  List<dynamic> _lessonPlans = const [];
  String _nectaLevel = 'CSEE';
  List<dynamic> _nectaConfigs = const [];
  List<dynamic> _nectaCandidates = const [];
  Map<String, dynamic> _nectaAnalytics = const {};
  List<dynamic> _nectaResults = const [];
  List<dynamic> _gpsPositions = const [];
  List<dynamic> _purchaseOrders = const [];
  List<dynamic> _assets = const [];
  List<dynamic> _glEntries = const [];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<Map<String, dynamic>> _safeGet(Dio dio, String path) async {
    try {
      final res = await dio.get<Map<String, dynamic>>(path);
      return res.data ?? const {'items': []};
    } catch (_) {
      return const {'items': []};
    }
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);
    final dio = ref.read(dioProvider);
    final roles = ref.read(authSessionProvider)?.roles ?? const <UserRole>{};
    final canFinance = roles.any((r) => const {
          UserRole.superAdmin,
          UserRole.administration,
          UserRole.headmaster,
          UserRole.headmasterLower,
          UserRole.headmasterSecondary,
          UserRole.accountsStaff,
          UserRole.procurementAccountant,
          UserRole.chiefAccountant,
        }.contains(r));
    final canAssets = canFinance ||
        roles.any((r) => const {
              UserRole.storekeeper,
              UserRole.academicMaster,
              UserRole.boardingGuardian,
              UserRole.securityOfficer,
              UserRole.healthOfficer,
            }.contains(r));
    try {
      final results = await Future.wait([
        _safeGet(dio, '/api/v1/library/books'),
        _safeGet(dio, '/api/v1/library/loans'),
        _safeGet(dio, '/api/v1/lms/materials'),
        _safeGet(dio, '/api/v1/lms/assignments'),
        _safeGet(dio, '/api/v1/lms/quizzes'),
        _safeGet(dio, '/api/v1/academics/necta/results'),
        _safeGet(dio, '/api/v1/telemetry/gps/latest'),
        canFinance ? _safeGet(dio, '/api/v1/procurement/orders') : Future.value(const <String, dynamic>{'items': []}),
        canAssets ? _safeGet(dio, '/api/v1/assets') : Future.value(const <String, dynamic>{'items': []}),
        canFinance ? _safeGet(dio, '/api/v1/accounting/ledger-entries') : Future.value(const <String, dynamic>{'items': []}),
        _safeGet(dio, '/api/v1/lms/virtual-sessions'),
        _safeGet(dio, '/api/v1/lms/forum'),
        _safeGet(dio, '/api/v1/lms/lesson-plans'),
        _safeGet(dio, '/api/v1/academics/necta/config'),
        _safeGet(dio, '/api/v1/academics/necta/candidates?examLevel=$_nectaLevel'),
        _safeGet(dio, '/api/v1/academics/necta/analytics?examLevel=$_nectaLevel'),
      ]);
      if (!mounted) return;
      setState(() {
        _books = (results[0]['items'] as List<dynamic>?) ?? const [];
        _loans = (results[1]['items'] as List<dynamic>?) ?? const [];
        _lmsMaterials = (results[2]['items'] as List<dynamic>?) ?? const [];
        _assignments = (results[3]['items'] as List<dynamic>?) ?? const [];
        _quizzes = (results[4]['items'] as List<dynamic>?) ?? const [];
        _nectaResults = (results[5]['items'] as List<dynamic>?) ?? const [];
        _gpsPositions = (results[6]['items'] as List<dynamic>?) ?? const [];
        _purchaseOrders = (results[7]['items'] as List<dynamic>?) ?? const [];
        _assets = (results[8]['items'] as List<dynamic>?) ?? const [];
        _glEntries = (results[9]['items'] as List<dynamic>?) ?? const [];
        _virtualSessions = (results[10]['items'] as List<dynamic>?) ?? const [];
        _forumPosts = (results[11]['items'] as List<dynamic>?) ?? const [];
        _lessonPlans = (results[12]['items'] as List<dynamic>?) ?? const [];
        _nectaConfigs = (results[13]['items'] as List<dynamic>?) ?? const [];
        _nectaCandidates = (results[14]['items'] as List<dynamic>?) ?? const [];
        _nectaAnalytics = results[15];
        _status = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = 'Unable to load enterprise modules: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _submitQueuedOrLive(String path, Map<String, dynamic> payload, String label) async {
    try {
      final res = await ref.read(offlineSyncServiceProvider).sendOrQueue(
            method: 'POST',
            path: path,
            data: payload,
          );
      if (!mounted) return;
      setState(() {
        _status = res.queued ? '$label queued offline for sync.' : '$label saved.';
      });
      if (!res.queued) await _loadAll();
    } catch (e) {
      if (!mounted) return;
      setState(() => _status = '$label failed: $e');
    }
  }

  Future<void> _promptTwoFields({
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
            const SizedBox(height: AppSpacing.sm),
            TextField(controller: c2, decoration: InputDecoration(labelText: label2)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true) {
      await onSubmit(c1.text.trim(), c2.text.trim());
    }
    c1.dispose();
    c2.dispose();
  }

  Future<void> _openQuizPlayer(Map<String, dynamic> quiz) async {
    final rawQ = quiz['questions'] ?? quiz['questions_json'];
    final List<dynamic> decoded = rawQ is String
        ? (jsonDecode(rawQ) as List<dynamic>)
        : (rawQ as List<dynamic>? ?? const []);
    final questions = decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    if (questions.isEmpty) {
      setState(() => _status = 'This quiz has no questions yet.');
      return;
    }

    final durationMin = _toInt(quiz['durationMinutes'], 15);
    final selected = List<int?>.filled(questions.length, null);

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _CbtQuizPlayerDialog(
        title: '${quiz['title'] ?? 'CBT Quiz'}',
        durationMinutes: durationMin,
        questions: questions,
        selected: selected,
        onSubmit: (answers) async {
          final studentId = ref.read(authSessionProvider)?.userId ?? '';
          final res = await ref.read(dioProvider).post<Map<String, dynamic>>(
            '/api/v1/lms/quizzes/attempt',
            data: {
              'quizId': quiz['id'],
              if (studentId.isNotEmpty) 'studentId': studentId,
              'answers': answers,
            },
          );
          return res.data ?? const {};
        },
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _status =
            'Quiz submitted: ${result['correct'] ?? 0}/${result['totalQuestions'] ?? questions.length} (${result['score'] ?? 0}%).';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingSync = ref.watch(pendingOfflineSyncCountProvider).valueOrNull ?? 0;
    final wsEvent = ref.watch(realtimeWsEventsProvider).valueOrNull;

    return DefaultTabController(
      initialIndex: widget.initialTabIndex,
      length: 5,
      child: ErpPageScaffold(
        scrollBody: false,
        title: 'Enterprise Suite',
        subtitle: wsEvent == null
            ? 'Library, LMS, NECTA, Telemetry & Accounting'
            : 'Live WS: ${wsEvent['type'] ?? 'connected'}',
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/enterprise-hub'),
            icon: const Icon(Icons.workspaces_outlined, size: 18),
            label: const Text('Operations Hub'),
          ),
          if (pendingSync > 0)
            TextButton.icon(
              onPressed: () async {
                final res = await ref.read(offlineSyncServiceProvider).syncPending();
                if (!mounted) return;
                setState(() => _status = 'Synced ${res.flushed} queued actions (${res.remaining} pending).');
                await _loadAll();
              },
              icon: const Icon(Icons.sync),
              label: Text('Sync ($pendingSync)'),
            ),
          IconButton(onPressed: _loadAll, icon: const Icon(Icons.refresh)),
        ],
        child: Column(
          children: [
            if (_status != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Text(_status!, style: Theme.of(context).textTheme.bodySmall),
              ),
            const TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: 'Library'),
                Tab(text: 'LMS & Quizzes'),
                Tab(text: 'NECTA'),
                Tab(text: 'Telemetry'),
                Tab(text: 'Procurement & GL'),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : TabBarView(
                      children: [
                        _buildLibraryTab(),
                        _buildLmsTab(),
                        _buildNectaTab(),
                        _buildTelemetryTab(),
                        _buildFinanceTab(),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLibraryTab() {
    final activeLoans = _loans.where((l) => '${l['status']}'.toUpperCase() != 'RETURNED').toList();
    final returnedLoans = _loans.where((l) => '${l['status']}'.toUpperCase() == 'RETURNED').toList();

    return ListView(
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Add Library Book',
                label1: 'Book Title',
                label2: 'Author',
                onSubmit: (title, author) => _submitQueuedOrLive(
                  '/api/v1/library/books',
                  {'title': title, 'author': author, 'isbn': 'ISBN-${DateTime.now().millisecond}', 'totalCopies': 2},
                  'Book',
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Book'),
            ),
            if (_books.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => _promptTwoFields(
                  title: 'Issue Book',
                  label1: 'Book ID',
                  label2: 'Borrower ID',
                  initial1: '${_books.first['id'] ?? ''}',
                  onSubmit: (bookId, borrowerId) => _submitQueuedOrLive(
                    '/api/v1/library/loans/issue',
                    {'bookId': bookId, 'borrowerId': borrowerId},
                    'Book loan',
                  ),
                ),
                icon: const Icon(Icons.output),
                label: const Text('Issue Loan'),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Library Catalog (${_books.length})',
          child: _books.isEmpty
              ? const Text('No library books recorded yet.')
              : Column(
                  children: _books
                      .map((b) => ListTile(
                            dense: true,
                            title: Text('${b['title'] ?? b['id']}'),
                            subtitle: Text(
                              '${b['author'] ?? ''} · Copies: ${b['availableCopies'] ?? b['available_copies'] ?? 0}/${b['totalCopies'] ?? b['total_copies'] ?? 0}',
                            ),
                          ))
                      .toList(),
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Active Loans (${activeLoans.length})',
          child: activeLoans.isEmpty
              ? const Text('No active unreturned loans.')
              : Column(
                  children: activeLoans
                      .map((l) => ListTile(
                            dense: true,
                            title: Text('Book: ${l['bookId'] ?? l['book_id'] ?? l['id']}'),
                            subtitle: Text('Borrower: ${l['borrowerId'] ?? l['borrower_id'] ?? ''} · ${l['status'] ?? ''}'),
                            trailing: OutlinedButton(
                              onPressed: () => _submitQueuedOrLive(
                                '/api/v1/library/loans/return',
                                {'loanId': l['id'], 'dailyFineTzs': 500},
                                'Book return',
                              ),
                              child: const Text('Return'),
                            ),
                          ))
                      .toList(),
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Returned History (${returnedLoans.length})',
          child: returnedLoans.isEmpty
              ? const Text('No returned loans yet.')
              : Column(
                  children: returnedLoans
                      .map((l) => ListTile(
                            dense: true,
                            title: Text('Book: ${l['bookId'] ?? l['book_id'] ?? l['id']}'),
                            subtitle: Text(
                              'Borrower: ${l['borrowerId'] ?? l['borrower_id'] ?? ''} · Fine: TZS ${l['fineTzs'] ?? l['fine_tzs'] ?? 0}',
                            ),
                          ))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildLmsTab() {
    return ListView(
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Upload LMS Material',
                label1: 'Title',
                label2: 'Subject',
                onSubmit: (title, subject) => _submitQueuedOrLive(
                  '/api/v1/lms/materials',
                  {'subjectName': subject, 'title': title},
                  'LMS material',
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Material'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Create Assignment',
                label1: 'Assignment Title',
                label2: 'Due Date (YYYY-MM-DD)',
                onSubmit: (title, due) => _submitQueuedOrLive(
                  '/api/v1/lms/assignments',
                  {'title': title, 'dueDate': due},
                  'Assignment',
                ),
              ),
              icon: const Icon(Icons.assignment_outlined),
              label: const Text('Create Assignment'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Create Auto-Graded Quiz',
                label1: 'Quiz Title',
                label2: 'Subject',
                onSubmit: (title, subject) => _submitQueuedOrLive(
                  '/api/v1/lms/quizzes',
                  {
                    'subjectName': subject,
                    'title': title,
                    'durationMinutes': 15,
                    'questions': const <Map<String, dynamic>>[],
                  },
                  'CBT quiz',
                ),
              ),
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('Create Quiz'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Schedule Virtual Classroom',
                label1: 'Session Title',
                label2: 'Meeting URL (Zoom / Meet / Jitsi)',
                onSubmit: (title, url) => _submitQueuedOrLive(
                  '/api/v1/lms/virtual-sessions',
                  {'title': title, 'meetingUrl': url, 'provider': 'MEET'},
                  'Virtual classroom',
                ),
              ),
              icon: const Icon(Icons.video_call_outlined),
              label: const Text('Virtual Class'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Post to Course Forum',
                label1: 'Topic Title',
                label2: 'Message / Question',
                onSubmit: (title, body) => _submitQueuedOrLive(
                  '/api/v1/lms/forum',
                  {'title': title, 'body': body},
                  'Forum post',
                ),
              ),
              icon: const Icon(Icons.forum_outlined),
              label: const Text('Forum Post'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Add Lesson Plan',
                label1: 'Topic',
                label2: 'Week Number',
                initial2: '1',
                onSubmit: (topic, wk) => _submitQueuedOrLive(
                  '/api/v1/lms/lesson-plans',
                  {'topic': topic, 'weekNumber': int.tryParse(wk) ?? 1, 'status': 'PLANNED'},
                  'Lesson plan',
                ),
              ),
              icon: const Icon(Icons.menu_book_outlined),
              label: const Text('Lesson Plan'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _buildListCard('LMS Materials', _lmsMaterials, 'No LMS materials uploaded yet.'),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Live Virtual Classrooms (${_virtualSessions.length})',
          child: _virtualSessions.isEmpty
              ? const Text('No virtual classrooms scheduled yet.')
              : Column(
                  children: _virtualSessions
                      .map((v) => ListTile(
                            dense: true,
                            leading: const Icon(Icons.video_call_outlined),
                            title: Text('${v['title'] ?? v['id']} (${v['provider'] ?? 'MEET'})'),
                            subtitle: Text('${v['subjectName'] ?? ''} · ${v['meetingUrl'] ?? ''}'),
                          ))
                      .toList(),
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Course Discussion Forum (${_forumPosts.length}) & Lesson Plans (${_lessonPlans.length})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_forumPosts.isEmpty && _lessonPlans.isEmpty) const Text('No forum threads or lesson plans yet.'),
              for (final p in _forumPosts)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.forum_outlined),
                  title: Text('${p['title'] ?? ''} — ${p['authorName'] ?? ''}'),
                  subtitle: Text('${p['body'] ?? ''}'),
                ),
              for (final lp in _lessonPlans)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.fact_check_outlined),
                  title: Text('Week ${lp['weekNumber'] ?? 1}: ${lp['topic'] ?? ''}'),
                  subtitle: Text('${lp['subjectName'] ?? ''} · ${lp['status'] ?? 'PLANNED'}'),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Assignments (${_assignments.length})',
          child: _assignments.isEmpty
              ? const Text('No assignments created yet.')
              : Column(
                  children: _assignments
                      .map((a) => ListTile(
                            dense: true,
                            title: Text('${a['title'] ?? a['id']}'),
                            subtitle: Text('${a['subjectName'] ?? a['subject_name'] ?? ''} · Due: ${a['dueDate'] ?? a['due_date'] ?? ''}'),
                            trailing: OutlinedButton(
                              onPressed: () => _promptTwoFields(
                                title: 'Submit Assignment',
                                label1: 'Student ID',
                                label2: 'Answer',
                                onSubmit: (studId, ans) => _submitQueuedOrLive(
                                  '/api/v1/lms/submissions',
                                  {'assignmentId': a['id'], 'studentId': studId, 'answerText': ans},
                                  'Assignment submission',
                                ),
                              ),
                              child: const Text('Submit'),
                            ),
                          ))
                      .toList(),
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'CBT Quizzes (${_quizzes.length})',
          child: _quizzes.isEmpty
              ? const Text('No CBT quizzes created yet.')
              : Column(
                  children: _quizzes
                      .map((q) => ListTile(
                            dense: true,
                            title: Text('${q['title'] ?? q['id']}'),
                            subtitle: Text(
                              '${q['subjectName'] ?? q['subject_name'] ?? ''} · ${q['durationMinutes'] ?? q['duration_minutes'] ?? 30} min',
                            ),
                            trailing: FilledButton.tonalIcon(
                              onPressed: () => _openQuizPlayer(Map<String, dynamic>.from(q as Map)),
                              icon: const Icon(Icons.play_arrow, size: 18),
                              label: const Text('Take Quiz'),
                            ),
                          ))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildNectaTab() {
    final activeCfg = _nectaConfigs
        .whereType<Map>()
        .where((c) => '${c['examLevel'] ?? ''}'.toUpperCase() == _nectaLevel)
        .firstOrNull;
    final defaultCenter = '${activeCfg?['centerNumber'] ?? ''}';
    final divCounts = (_nectaAnalytics['divisionCounts'] as Map?)?.cast<String, dynamic>() ?? const {};
    final subjGpa = (_nectaAnalytics['subjectAveragePoints'] as Map?)?.cast<String, dynamic>() ?? const {};

    return ListView(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Exam Level:', style: TextStyle(fontWeight: FontWeight.w600)),
            for (final lvl in const ['SFNA', 'PSLE', 'FTNA', 'CSEE', 'ACSEE'])
              ChoiceChip(
                label: Text(lvl),
                selected: _nectaLevel == lvl,
                onSelected: (_) {
                  setState(() => _nectaLevel = lvl);
                  _loadAll();
                },
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (activeCfg != null)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(
              'NECTA Center: ${activeCfg['centerNumber']} · ${activeCfg['centerName']} (${activeCfg['targetClass'] ?? ''} · ${activeCfg['academicYear'] ?? ''})',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Configure $_nectaLevel Center',
                label1: 'Center Number (e.g. S0101 / P0101)',
                label2: 'Center Name',
                initial1: defaultCenter,
                initial2: '${activeCfg?['centerName'] ?? ''}',
                onSubmit: (centerNo, centerName) => _submitQueuedOrLive(
                  '/api/v1/academics/necta/config',
                  {'examLevel': _nectaLevel, 'centerNumber': centerNo, 'centerName': centerName},
                  'NECTA center config',
                ),
              ),
              icon: const Icon(Icons.settings_outlined),
              label: const Text('Center Config'),
            ),
            FilledButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Sync Class Students & CA to $_nectaLevel',
                label1: 'Class Name (blank = all school students)',
                label2: 'Center Number',
                initial2: defaultCenter,
                onSubmit: (cls, centerNo) => _submitQueuedOrLive(
                  '/api/v1/academics/necta/candidates/sync-class',
                  {'examLevel': _nectaLevel, 'className': cls, 'centerNumber': centerNo},
                  'NECTA class sync',
                ),
              ),
              icon: const Icon(Icons.sync_alt),
              label: const Text('Sync Class & CA'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Register $_nectaLevel Candidate',
                label1: 'Candidate Number (e.g. $defaultCenter-0001)',
                label2: 'Full Name',
                onSubmit: (candNo, fullName) => _submitQueuedOrLive(
                  '/api/v1/academics/necta/candidates',
                  {
                    'examLevel': _nectaLevel,
                    'centerNumber': defaultCenter,
                    'candidateNumber': candNo,
                    'studentId': candNo,
                    'fullName': fullName,
                    'gender': 'F',
                    'subjects': _nectaLevel == 'ACSEE'
                        ? ['PHYS', 'CHEM', 'MATH', 'GS']
                        : _nectaLevel == 'PSLE' || _nectaLevel == 'SFNA'
                            ? ['KISW', 'ENGL', 'MATH', 'SCIE', 'CIV']
                            : ['CIV', 'HIST', 'GEO', 'KISW', 'ENGL', 'BIO', 'MATH'],
                  },
                  'NECTA candidate',
                ),
              ),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Register Candidate'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _promptTwoFields(
                title: 'Import $_nectaLevel Result (Auto-Division)',
                label1: 'Candidate Number (e.g. S0101-0001)',
                label2: 'Grades (e.g. CIV:B, HIST:A, GEO:B, KISW:A, ENGL:C, BIO:B, MATH:A) or Division',
                initial1: defaultCenter.isNotEmpty ? '$defaultCenter-' : '',
                onSubmit: (candNo, rawGradesOrDiv) {
                  final hasColons = rawGradesOrDiv.contains(':') || rawGradesOrDiv.contains('=');
                  return _submitQueuedOrLive(
                    '/api/v1/academics/necta/results/import',
                    {
                      'items': [
                        {
                          'examLevel': _nectaLevel,
                          'candidateNumber': candNo,
                          if (hasColons) 'gradesText': rawGradesOrDiv else 'division': rawGradesOrDiv,
                        },
                      ],
                    },
                    'NECTA result import',
                  );
                },
              ),
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Import Result'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
                        '/api/v1/academics/necta/export?examLevel=$_nectaLevel&type=registration&format=excel',
                      );
                  final b64 = res.data?['contentBase64'] as String? ?? '';
                  if (!mounted) return;
                  setState(() {
                    _status = 'Exported ${res.data?['fileName'] ?? 'necta.xlsx'} (${base64Decode(b64).length} bytes).';
                  });
                } catch (e) {
                  if (!mounted) return;
                  setState(() => _status = 'Export failed: $e');
                }
              },
              icon: const Icon(Icons.download_outlined),
              label: const Text('Export Reg XLSX'),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  final res = await ref.read(dioProvider).get<Map<String, dynamic>>(
                        '/api/v1/academics/necta/export?examLevel=$_nectaLevel&type=ca&format=excel',
                      );
                  final b64 = res.data?['contentBase64'] as String? ?? '';
                  if (!mounted) return;
                  setState(() {
                    _status = 'Exported ${res.data?['fileName'] ?? 'necta_ca.xlsx'} (${base64Decode(b64).length} bytes).';
                  });
                } catch (e) {
                  if (!mounted) return;
                  setState(() => _status = 'CA export failed: $e');
                }
              },
              icon: const Icon(Icons.table_chart_outlined),
              label: const Text('Export CA XLSX'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: '$_nectaLevel School Performance Analytics',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Registered: ${_nectaAnalytics['registeredCandidates'] ?? _nectaCandidates.length} · '
                'Published: ${_nectaAnalytics['resultsPublished'] ?? 0} · '
                'Pass Rate: ${_nectaAnalytics['passRatePct'] ?? 0}%',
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
                  'Subject Mean Points (lower = better): ${subjGpa.entries.map((e) => '${e.key}: ${e.value}').join(' · ')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Registered $_nectaLevel Candidates (${_nectaCandidates.length})',
          child: _nectaCandidates.isEmpty
              ? const Text('No NECTA candidates registered for this exam level yet.')
              : Column(
                  children: _nectaCandidates
                      .map((c) => ListTile(
                            dense: true,
                            title: Text('${c['candidateNumber'] ?? ''} · ${c['fullName'] ?? ''}'),
                            subtitle: Text(
                              'PReM: ${c['premNumber'] ?? '—'} · Status: ${c['status'] ?? 'REGISTERED'} · '
                              'Subjects: ${(c['subjects'] is List) ? (c['subjects'] as List).join(', ') : ''}',
                            ),
                          ))
                      .toList(),
                ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'NECTA Results (${_nectaResults.length})',
          child: _nectaResults.isEmpty
              ? const Text('No NECTA results imported yet.')
              : Column(
                  children: _nectaResults
                      .map((r) {
                        final g = r['grades'] is Map ? (r['grades'] as Map) : const {};
                        final gradesSummary = g.isEmpty
                            ? ''
                            : ' · Grades: ${g.entries.map((e) => '${e.key}:${e.value}').join(' ')}';
                        return ListTile(
                          dense: true,
                          title: Text('${r['candidateNumber'] ?? r['candidate_number'] ?? r['id']}'),
                          subtitle: Text(
                            '${r['examLevel'] ?? r['exam_level'] ?? 'CSEE'} · Division ${r['division'] ?? '—'} · Points: ${r['points'] ?? '—'}$gradesSummary',
                          ),
                        );
                      })
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildTelemetryTab() {
    return ListView(
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Record Bus GPS Ping',
                label1: 'Vehicle ID',
                label2: 'Speed (km/h)',
                onSubmit: (vehicleId, speed) => _submitQueuedOrLive(
                  '/api/v1/telemetry/gps/ping',
                  {
                    'vehicleId': vehicleId,
                    'speedKmh': double.tryParse(speed) ?? 0,
                  },
                  'GPS ping',
                ),
              ),
              icon: const Icon(Icons.gps_fixed),
              label: const Text('Send GPS Ping'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Biometric Check-in',
                label1: 'Person / Student ID',
                label2: 'Direction (IN/OUT)',
                initial2: 'IN',
                onSubmit: (personId, dir) => _submitQueuedOrLive(
                  '/api/v1/telemetry/biometric/checkin',
                  {'personId': personId, 'direction': dir},
                  'Biometric check-in',
                ),
              ),
              icon: const Icon(Icons.fingerprint),
              label: const Text('Biometric Tap'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Smartcard / RFID Tap',
                label1: 'Card UID',
                label2: 'Student ID',
                onSubmit: (uid, studId) => _submitQueuedOrLive(
                  '/api/v1/telemetry/smartcard/tap',
                  {'cardUid': uid, 'studentId': studId, 'terminalType': 'CANTEEN', 'amountTzs': 0},
                  'Smartcard tap',
                ),
              ),
              icon: const Icon(Icons.credit_card_outlined),
              label: const Text('Smartcard Tap'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Campus Fleet Map (${_gpsPositions.length} active vehicles)',
          child: SizedBox(
            height: 180,
            child: _gpsPositions.isEmpty
                ? const Center(child: Text('Waiting for live vehicle GPS coordinates...'))
                : CustomPaint(
                    painter: _FleetRadarPainter(
                      _gpsPositions.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList(),
                      Theme.of(context).colorScheme.primary,
                    ),
                    child: const SizedBox.expand(),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Live Bus GPS (${_gpsPositions.length})',
          child: _gpsPositions.isEmpty
              ? const Text('No GPS telemetry pings recorded yet.')
              : Column(
                  children: _gpsPositions
                      .map((p) => ListTile(
                            dense: true,
                            leading: const Icon(Icons.directions_bus_outlined),
                            title: Text('${p['vehicleId'] ?? p['vehicle_id'] ?? p['id']}'),
                            subtitle: Text(
                              'Lat: ${p['latitude'] ?? '—'}, Lng: ${p['longitude'] ?? '—'} · Speed: ${p['speedKmh'] ?? p['speed_kmh'] ?? 0} km/h',
                            ),
                          ))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Widget _buildFinanceTab() {
    var totalDebit = 0.0;
    var totalCredit = 0.0;
    final accountTotals = <String, ({double debit, double credit})>{};
    for (final rawEntry in _glEntries.whereType<Map>()) {
      final entry = Map<String, dynamic>.from(rawEntry);
      totalDebit += _toDouble(entry['totalDebit'] ?? entry['total_debit']);
      totalCredit += _toDouble(entry['totalCredit'] ?? entry['total_credit']);
      final rawLines = entry['lines'] ?? entry['lines_json'];
      final linesList = rawLines is String
          ? (jsonDecode(rawLines) as List<dynamic>)
          : (rawLines as List<dynamic>? ?? const []);
      for (final rawLine in linesList.whereType<Map>()) {
        final code = '${rawLine['accountCode'] ?? '—'}';
        final d = _toDouble(rawLine['debit']);
        final c = _toDouble(rawLine['credit']);
        final prev = accountTotals[code] ?? (debit: 0.0, credit: 0.0);
        accountTotals[code] = (debit: prev.debit + d, credit: prev.credit + c);
      }
    }
    final balanced = (totalDebit - totalCredit).abs() < 0.01;

    return ListView(
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            FilledButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Create Purchase Order',
                label1: 'Vendor Name',
                label2: 'Total Amount (TZS)',
                onSubmit: (vendor, total) => _submitQueuedOrLive(
                  '/api/v1/procurement/orders',
                  {'vendorName': vendor, 'totalTzs': double.tryParse(total) ?? 0},
                  'Purchase order',
                ),
              ),
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('New Purchase Order'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Register Fixed Asset',
                label1: 'Asset Tag',
                label2: 'Asset Name',
                onSubmit: (tag, name) => _submitQueuedOrLive(
                  '/api/v1/assets',
                  {'assetTag': tag, 'name': name, 'purchaseCostTzs': 1000000},
                  'Asset',
                ),
              ),
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Register Asset'),
            ),
            OutlinedButton.icon(
              onPressed: () => _promptTwoFields(
                title: 'Post Balanced GL Journal',
                label1: 'Reference',
                label2: 'Amount (TZS)',
                onSubmit: (refNo, amountText) {
                  final amt = double.tryParse(amountText) ?? 0;
                  return _submitQueuedOrLive(
                    '/api/v1/accounting/ledger-entries',
                    {
                      'reference': refNo,
                      'description': 'Manual GL entry',
                      'lines': [
                        {'accountCode': '1000', 'debit': amt, 'credit': 0},
                        {'accountCode': '4000', 'debit': 0, 'credit': amt},
                      ],
                    },
                    'GL journal entry',
                  );
                },
              ),
              icon: const Icon(Icons.account_balance_outlined),
              label: const Text('Post GL Entry'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ErpSectionCard(
          title: 'Trial Balance Summary (${balanced ? "BALANCED" : "UNBALANCED"})',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.md,
                children: [
                  Chip(
                    label: Text('Total Debits: TZS ${totalDebit.toStringAsFixed(0)}'),
                    backgroundColor: AppColors.success.withValues(alpha: 0.12),
                  ),
                  Chip(
                    label: Text('Total Credits: TZS ${totalCredit.toStringAsFixed(0)}'),
                    backgroundColor: AppColors.seed.withValues(alpha: 0.12),
                  ),
                ],
              ),
              if (accountTotals.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                for (final e in accountTotals.entries)
                  ListTile(
                    dense: true,
                    title: Text('Account ${e.key}'),
                    subtitle: Text(
                      'Debit: TZS ${e.value.debit.toStringAsFixed(0)} · Credit: TZS ${e.value.credit.toStringAsFixed(0)}',
                    ),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _buildListCard('Purchase Orders', _purchaseOrders, 'No purchase orders recorded yet.'),
        const SizedBox(height: AppSpacing.md),
        _buildListCard('Fixed Assets', _assets, 'No school assets registered yet.'),
        const SizedBox(height: AppSpacing.md),
        _buildListCard('GL Journal Entries', _glEntries, 'No GL journal entries posted yet.'),
      ],
    );
  }

  Widget _buildListCard(String title, List<dynamic> items, String emptyText) {
    return ErpSectionCard(
      title: '$title (${items.length})',
      child: items.isEmpty
          ? Text(emptyText)
          : Column(
              children: items
                  .map((item) => ListTile(
                        dense: true,
                        title: Text(
                          '${item['title'] ?? item['name'] ?? item['candidateNumber'] ?? item['vehicleId'] ?? item['vendorName'] ?? item['reference'] ?? item['id']}',
                        ),
                        subtitle: Text(
                          '${item['author'] ?? item['subjectName'] ?? item['division'] ?? item['speedKmh'] ?? item['totalTzs'] ?? item['totalDebit'] ?? item['status'] ?? ''}',
                        ),
                      ))
                  .toList(),
            ),
    );
  }
}

class _CbtQuizPlayerDialog extends StatefulWidget {
  const _CbtQuizPlayerDialog({
    required this.title,
    required this.durationMinutes,
    required this.questions,
    required this.selected,
    required this.onSubmit,
  });

  final String title;
  final int durationMinutes;
  final List<Map<String, dynamic>> questions;
  final List<int?> selected;
  final Future<Map<String, dynamic>> Function(List<int?> answers) onSubmit;

  @override
  State<_CbtQuizPlayerDialog> createState() => _CbtQuizPlayerDialogState();
}

class _CbtQuizPlayerDialogState extends State<_CbtQuizPlayerDialog> {
  late int _remainingSec;
  Timer? _timer;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _remainingSec = widget.durationMinutes * 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_remainingSec <= 1) {
        _timer?.cancel();
        _finish();
      } else {
        setState(() => _remainingSec--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final res = await widget.onSubmit(widget.selected);
      if (mounted) Navigator.pop(context, res);
    } catch (_) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mins = (_remainingSec ~/ 60).toString().padLeft(2, '0');
    final secs = (_remainingSec % 60).toString().padLeft(2, '0');
    return AlertDialog(
      title: Row(
        children: [
          Expanded(child: Text(widget.title)),
          Chip(
            avatar: const Icon(Icons.timer_outlined, size: 16),
            label: Text('$mins:$secs'),
          ),
        ],
      ),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < widget.questions.length; i++) ...[
                Text(
                  '${i + 1}. ${widget.questions[i]['prompt'] ?? 'Question ${i + 1}'}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                Builder(builder: (_) {
                  final opts = (widget.questions[i]['options'] as List<dynamic>?) ??
                      const ['Option A', 'Option B', 'Option C', 'Option D'];
                  return Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (var j = 0; j < opts.length; j++)
                        ChoiceChip(
                          label: Text('${opts[j]}'),
                          selected: widget.selected[i] == j,
                          onSelected: (_) => setState(() => widget.selected[i] = j),
                        ),
                    ],
                  );
                }),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _submitting ? null : () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: _submitting ? null : _finish,
          child: Text(_submitting ? 'Submitting...' : 'Submit Quiz'),
        ),
      ],
    );
  }
}

class _FleetRadarPainter extends CustomPainter {
  _FleetRadarPainter(this.positions, this.accent);

  final List<Map<String, dynamic>> positions;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final dx = size.width * i / 4;
      final dy = size.height * i / 4;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), gridPaint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), gridPaint);
    }

    final lats = positions.map((p) => _toDouble(p['latitude'])).toList();
    final lngs = positions.map((p) => _toDouble(p['longitude'])).toList();
    final minLat = lats.reduce(math.min);
    final maxLat = lats.reduce(math.max);
    final minLng = lngs.reduce(math.min);
    final maxLng = lngs.reduce(math.max);
    final latSpan = (maxLat - minLat).abs() < 0.0001 ? 0.01 : (maxLat - minLat);
    final lngSpan = (maxLng - minLng).abs() < 0.0001 ? 0.01 : (maxLng - minLng);

    final dotPaint = Paint()..color = accent;
    final haloPaint = Paint()..color = accent.withValues(alpha: 0.2);

    for (var i = 0; i < positions.length; i++) {
      final nx = 0.15 + 0.7 * ((lngs[i] - minLng) / lngSpan);
      final ny = 0.85 - 0.7 * ((lats[i] - minLat) / latSpan);
      final center = Offset(size.width * nx, size.height * ny);
      canvas.drawCircle(center, 12, haloPaint);
      canvas.drawCircle(center, 6, dotPaint);

      final label = '${positions[i]['vehicleId'] ?? 'bus'} (${positions[i]['speedKmh'] ?? 0} km/h)';
      final tp = TextPainter(
        text: TextSpan(text: label, style: TextStyle(fontSize: 11, color: accent, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset((center.dx + 10).clamp(4, size.width - tp.width - 4), (center.dy - 8).clamp(4, size.height - 18)));
    }
  }

  @override
  bool shouldRepaint(covariant _FleetRadarPainter oldDelegate) => oldDelegate.positions != positions;
}

double _toDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse('${value ?? ''}'.trim()) ?? fallback;
}

int _toInt(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  final raw = '${value ?? ''}'.trim();
  return int.tryParse(raw) ?? double.tryParse(raw)?.toInt() ?? fallback;
}
