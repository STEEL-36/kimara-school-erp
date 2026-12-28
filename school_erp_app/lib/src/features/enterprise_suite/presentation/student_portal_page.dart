import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';

/// Dedicated Student Self-Service Portal (`/student`).
class StudentPortalPage extends ConsumerStatefulWidget {
  const StudentPortalPage({super.key});

  @override
  ConsumerState<StudentPortalPage> createState() => _StudentPortalPageState();
}

class _StudentPortalPageState extends ConsumerState<StudentPortalPage> {
  bool _loading = true;
  String? _error;
  Map<String, dynamic> _data = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await ref.read(dioProvider).get<Map<String, dynamic>>('/api/v1/student-portal/dashboard');
      if (!mounted) return;
      setState(() {
        _data = res.data ?? const {};
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  Future<void> _postForumQuestion() async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ask Course Question'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Topic / Subject')),
            const SizedBox(height: 8),
            TextField(controller: bodyCtrl, decoration: const InputDecoration(labelText: 'Question / Message'), maxLines: 3),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Post')),
        ],
      ),
    );
    if (ok == true && bodyCtrl.text.trim().isNotEmpty) {
      await ref.read(dioProvider).post('/api/v1/lms/forum', data: {
        'title': titleCtrl.text.trim().isEmpty ? 'Student Question' : titleCtrl.text.trim(),
        'body': bodyCtrl.text.trim(),
      });
      await _load();
    }
    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wallet = (_data['wallet'] as Map?)?.cast<String, dynamic>() ?? const {};
    final assignments = (_data['assignments'] as List<dynamic>?) ?? const [];
    final quizzes = (_data['quizzes'] as List<dynamic>?) ?? const [];
    final sessions = (_data['virtualSessions'] as List<dynamic>?) ?? const [];
    final forum = (_data['forumPosts'] as List<dynamic>?) ?? const [];
    final loans = (_data['libraryLoans'] as List<dynamic>?) ?? const [];
    final certs = (_data['certificates'] as List<dynamic>?) ?? const [];

    return ErpPageScaffold(
      title: 'Student Self-Service Portal',
      subtitle: 'Assignments, live classes, campus wallet, library & certificates',
      scrollBody: false,
      actions: [
        IconButton(onPressed: _loading ? null : _load, icon: const Icon(Icons.refresh)),
      ],
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Could not load student portal: $_error'))
              : ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Card(
                      child: ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.account_balance_wallet_outlined)),
                        title: Text('Cashless Campus Wallet (${_data['studentName'] ?? 'Student'})'),
                        subtitle: Text('Balance: TZS ${wallet['balanceTzs'] ?? 0} · Daily cap: TZS ${wallet['dailyLimitTzs'] ?? 15000}'),
                        trailing: Chip(
                          label: const Text('ACTIVE'),
                          backgroundColor: AppColors.success.withValues(alpha: 0.14),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _section('Live Virtual Classrooms (${sessions.length})', sessions.map((s) {
                      final m = s as Map;
                      return ListTile(
                        leading: const Icon(Icons.video_call_outlined),
                        title: Text('${m['title'] ?? 'Class Session'}'),
                        subtitle: Text('${m['subjectName']} · ${m['provider']} · ${m['scheduledAt']}\n${m['meetingUrl']}'),
                      );
                    }).toList()),
                    const SizedBox(height: AppSpacing.sm),
                    _section('Assignments (${assignments.length}) & Quizzes (${quizzes.length})', [
                      for (final a in assignments.whereType<Map>())
                        ListTile(
                          leading: const Icon(Icons.assignment_outlined),
                          title: Text('${a['title']}'),
                          subtitle: Text('${a['subjectName']} · Due ${a['dueDate']}'),
                        ),
                      for (final q in quizzes.whereType<Map>())
                        ListTile(
                          leading: const Icon(Icons.quiz_outlined),
                          title: Text('${q['title']}'),
                          subtitle: Text('${q['className']} · ${q['durationMinutes'] ?? 30} min'),
                        ),
                    ]),
                    const SizedBox(height: AppSpacing.sm),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Course Discussion Forum (${forum.length})', style: Theme.of(context).textTheme.titleMedium),
                                FilledButton.tonalIcon(
                                  onPressed: _postForumQuestion,
                                  icon: const Icon(Icons.forum_outlined),
                                  label: const Text('Ask Question'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            for (final p in forum.whereType<Map>())
                              ListTile(
                                dense: true,
                                title: Text('${p['title']} — ${p['authorName']}'),
                                subtitle: Text('${p['body']}'),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _section('Library Loans (${loans.length}) & Earned Certificates (${certs.length})', [
                      for (final l in loans.whereType<Map>())
                        ListTile(
                          leading: const Icon(Icons.menu_book_outlined),
                          title: Text('Book: ${l['bookId']} · ${l['status']}'),
                          subtitle: Text('Due: ${l['dueAt']}'),
                        ),
                      for (final c in certs.whereType<Map>())
                        ListTile(
                          leading: const Icon(Icons.verified_outlined, color: AppColors.success),
                          title: Text('${c['title']}'),
                          subtitle: Text('Verify Code: ${c['verifyCode']} · ${c['academicYear']}'),
                        ),
                    ]),
                  ],
                ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      child: ExpansionTile(
        initiallyExpanded: true,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        children: children.isEmpty
            ? [const Padding(padding: EdgeInsets.all(AppSpacing.md), child: Text('No records yet.'))]
            : children,
      ),
    );
  }
}
