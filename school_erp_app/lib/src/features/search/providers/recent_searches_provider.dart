import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Session-scoped recent global searches (max 8).
class RecentSearchesNotifier extends StateNotifier<List<String>> {
  RecentSearchesNotifier() : super(const []);

  void add(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    final next = [q, ...state.where((s) => s.toLowerCase() != q.toLowerCase())].take(8).toList();
    state = next;
  }

  void clear() => state = const [];
}

final recentSearchesProvider = StateNotifierProvider<RecentSearchesNotifier, List<String>>(
  (ref) => RecentSearchesNotifier(),
);

/// Quick navigation actions surfaced in the command palette.
const globalSearchQuickActions = <({String label, String route, String hint})>[
  (label: 'Student directory', route: '/students', hint: 'Browse all students'),
  (label: 'Admit student', route: '/students/admit', hint: 'New registration'),
  (label: 'Finance', route: '/finance', hint: 'Invoices & payments'),
  (label: 'Workflow queue', route: '/workflow', hint: 'Approvals & escalations'),
  (label: 'Communication center', route: '/communication-center', hint: 'Inbox & alerts'),
  (label: 'Mark attendance', route: '/academics', hint: 'Academics hub'),
];
