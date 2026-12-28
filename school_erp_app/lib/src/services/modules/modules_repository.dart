import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class ModuleListItem {
  const ModuleListItem({required this.id, required this.fields});
  final String id;
  final Map<String, dynamic> fields;

  factory ModuleListItem.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? '';
    final fields = Map<String, dynamic>.from(json)..remove('id');
    return ModuleListItem(id: id, fields: fields);
  }
}

class ModulesRepository {
  const ModulesRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> fetchSummary(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(path);
    return response.data ?? <String, dynamic>{};
  }

  Future<List<ModuleListItem>> fetchList(String path) async {
    final response = await _dio.get<Map<String, dynamic>>(path);
    final items = response.data?['items'] as List<dynamic>? ?? [];
    return items.map((e) => ModuleListItem.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<ModuleListItem> create(String path, Map<String, dynamic> body) async {
    final response = await _dio.post<Map<String, dynamic>>(path, data: body);
    return ModuleListItem.fromJson(Map<String, dynamic>.from(response.data ?? {}));
  }

  Future<ModuleListItem> update(String path, String id, Map<String, dynamic> body) async {
    final response = await _dio.put<Map<String, dynamic>>('$path/$id', data: body);
    return ModuleListItem.fromJson(Map<String, dynamic>.from(response.data ?? {}));
  }

  Future<void> delete(String path, String id) async {
    await _dio.delete<void>('$path/$id');
  }

  Future<ModuleListItem> markAttendance({
    required String className,
    required String date,
    required int present,
    required int absent,
    required int late,
    Map<String, String>? marks,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/academics/attendance/mark',
      data: {
        'className': className,
        'date': date,
        'present': present,
        'absent': absent,
        'late': late,
        if (marks != null && marks.isNotEmpty) 'marks': marks,
      },
    );
    return ModuleListItem.fromJson(Map<String, dynamic>.from(response.data ?? {}));
  }
}

final modulesRepositoryProvider = Provider<ModulesRepository>(
  (ref) => ModulesRepository(ref.watch(dioProvider)),
);
