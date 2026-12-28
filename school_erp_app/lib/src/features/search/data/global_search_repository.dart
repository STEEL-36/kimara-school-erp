import 'package:dio/dio.dart';
import 'package:flutter/material.dart' show IconData, Icons;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/sis_navigation_registry.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SearchResultItem {
  const SearchResultItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.route,
    required this.icon,
  });

  final String type;
  final String title;
  final String subtitle;
  final String route;
  final IconData icon;
}

class GlobalSearchRepository {
  const GlobalSearchRepository(this._dio);
  final Dio _dio;

  Future<List<SearchResultItem>> search({
    required String query,
    required Set<UserRole> roles,
    required String roleHeader,
    String? schoolId,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/v1/search',
        queryParameters: {'q': query},
        options: Options(),
      );
      final items = response.data?['items'] as List<dynamic>? ?? [];
      return items.map((raw) {
        final m = Map<String, dynamic>.from(raw as Map);
        return SearchResultItem(
          type: m['type'] as String? ?? 'page',
          title: m['title'] as String? ?? '',
          subtitle: m['subtitle'] as String? ?? '',
          route: m['route'] as String? ?? '/dashboard',
          icon: _iconForType(m['type'] as String? ?? 'page'),
        );
      }).toList();
    } catch (_) {
      return _localSearch(q, roles);
    }
  }

  List<SearchResultItem> _localSearch(String q, Set<UserRole> roles) {
    final results = <SearchResultItem>[];
    for (final entry in sisEntriesForRoles(roles)) {
      final haystack = '${entry.label} ${entry.category} ${entry.keywords.join(' ')}'.toLowerCase();
      if (haystack.contains(q)) {
        results.add(SearchResultItem(
          type: 'page',
          title: entry.label,
          subtitle: entry.category,
          route: entry.route,
          icon: entry.icon,
        ));
      }
    }
    return results.take(12).toList();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'student':
        return Icons.person_outline;
      case 'parent':
        return Icons.family_restroom_outlined;
      case 'teacher':
        return Icons.school_outlined;
      case 'invoice':
        return Icons.receipt_long_outlined;
      case 'workflow':
        return Icons.account_tree_outlined;
      case 'transport':
        return Icons.directions_bus_outlined;
      case 'boarding':
        return Icons.night_shelter_outlined;
      case 'discipline':
        return Icons.gavel_outlined;
      case 'health':
        return Icons.health_and_safety_outlined;
      case 'approval':
        return Icons.fact_check_outlined;
      case 'goal':
        return Icons.flag_outlined;
      case 'risk':
        return Icons.gpp_maybe_outlined;
      case 'page':
        return Icons.description_outlined;
      default:
        return Icons.search;
    }
  }
}

final globalSearchRepositoryProvider = Provider<GlobalSearchRepository>(
  (ref) => GlobalSearchRepository(ref.watch(dioProvider)),
);

final globalSearchProvider = FutureProvider.family<List<SearchResultItem>, String>((ref, query) async {
  final session = ref.watch(authSessionProvider);
  if (session == null || query.trim().isEmpty) return [];
  return ref.watch(globalSearchRepositoryProvider).search(
        query: query,
        roles: session.roles,
        roleHeader: session.primaryRoleCode,
      );
});
