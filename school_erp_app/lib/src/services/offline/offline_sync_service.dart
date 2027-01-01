import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_erp_app/src/services/network/connectivity_service.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

/// Queued write mutation captured while offline for FIFO replay on reconnect.
class OfflineMutation {
  OfflineMutation({
    required this.id,
    required this.method,
    required this.path,
    required this.data,
    required this.createdAtIso,
    this.retryCount = 0,
  });

  final String id;
  final String method;
  final String path;
  final dynamic data;
  final String createdAtIso;
  final int retryCount;

  OfflineMutation copyWith({int? retryCount}) => OfflineMutation(
        id: id,
        method: method,
        path: path,
        data: data,
        createdAtIso: createdAtIso,
        retryCount: retryCount ?? this.retryCount,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'method': method,
        'path': path,
        'data': data,
        'createdAtIso': createdAtIso,
        'retryCount': retryCount,
      };

  factory OfflineMutation.fromJson(Map<String, dynamic> json) => OfflineMutation(
        id: json['id']?.toString() ?? '',
        method: json['method']?.toString() ?? 'POST',
        path: json['path']?.toString() ?? '',
        data: json['data'],
        createdAtIso: json['createdAtIso']?.toString() ?? '',
        retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
      );
}

/// Offline mutation that collided with a newer server version (HTTP 409/412).
class OfflineSyncConflict {
  OfflineSyncConflict({
    required this.mutation,
    required this.statusCode,
    required this.serverMessage,
    required this.detectedAtIso,
  });

  final OfflineMutation mutation;
  final int statusCode;
  final String serverMessage;
  final String detectedAtIso;

  Map<String, dynamic> toJson() => {
        'mutation': mutation.toJson(),
        'statusCode': statusCode,
        'serverMessage': serverMessage,
        'detectedAtIso': detectedAtIso,
      };

  factory OfflineSyncConflict.fromJson(Map<String, dynamic> json) => OfflineSyncConflict(
        mutation: OfflineMutation.fromJson(Map<String, dynamic>.from(json['mutation'] as Map? ?? const {})),
        statusCode: (json['statusCode'] as num?)?.toInt() ?? 409,
        serverMessage: json['serverMessage']?.toString() ?? 'Version conflict',
        detectedAtIso: json['detectedAtIso']?.toString() ?? '',
      );
}

/// Offline response cache + persistent FIFO mutation queue replayed on reconnect.
class OfflineSyncService {
  OfflineSyncService({
    required Future<SharedPreferences> Function() prefsLoader,
    required Dio Function() dioReader,
    ConnectivityService? connectivity,
  })  : _prefsLoader = prefsLoader,
        _dioReader = dioReader,
        _connectivity = connectivity;

  static const _queueKey = 'school_erp_offline_mutation_queue_v1';
  static const _conflictsKey = 'school_erp_offline_conflicts_v1';
  static const _cachePrefix = 'school_erp_offline_cache_v1_';

  final Future<SharedPreferences> Function() _prefsLoader;
  final Dio Function() _dioReader;
  final ConnectivityService? _connectivity;
  final _pendingCountController = StreamController<int>.broadcast();
  final _conflictCountController = StreamController<int>.broadcast();
  StreamSubscription<bool>? _connectivitySub;
  bool _syncing = false;

  Stream<int> watchPendingCount() => _pendingCountController.stream;
  Stream<int> watchConflictCount() => _conflictCountController.stream;

  void startAutoSync() {
    _connectivitySub?.cancel();
    _connectivitySub = _connectivity?.watchOnline().listen((online) {
      if (online) {
        unawaited(syncPending());
      }
    });
  }

  Future<void> cacheResponse(String cacheKey, dynamic payload) async {
    final prefs = await _prefsLoader();
    await prefs.setString(
      '$_cachePrefix$cacheKey',
      jsonEncode({
        'cachedAt': DateTime.now().toUtc().toIso8601String(),
        'payload': payload,
      }),
    );
  }

  Future<dynamic> readCachedResponse(String cacheKey) async {
    final prefs = await _prefsLoader();
    final raw = prefs.getString('$_cachePrefix$cacheKey');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded['payload'];
    } catch (_) {
      return null;
    }
  }

  Future<List<OfflineMutation>> listPending() async {
    final prefs = await _prefsLoader();
    final raw = prefs.getString(_queueKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => OfflineMutation.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> enqueue({
    required String method,
    required String path,
    required dynamic data,
  }) async {
    final current = (await listPending()).toList();
    current.add(
      OfflineMutation(
        id: 'off-${DateTime.now().microsecondsSinceEpoch}',
        method: method.toUpperCase(),
        path: path,
        data: data,
        createdAtIso: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    await _saveQueue(current);
  }

  /// Sends immediately when online; queues locally if network/connection fails.
  Future<({bool queued, Response<dynamic>? response})> sendOrQueue({
    required String method,
    required String path,
    required dynamic data,
  }) async {
    try {
      final resp = await _dioReader().request<dynamic>(
        path,
        data: data,
        options: Options(method: method.toUpperCase()),
      );
      return (queued: false, response: resp);
    } on DioException catch (e) {
      if (_isNetworkFailure(e)) {
        await enqueue(method: method, path: path, data: data);
        return (queued: true, response: null);
      }
      rethrow;
    }
  }

  Future<({int flushed, int remaining})> syncPending() async {
    if (_syncing) {
      final pending = await listPending();
      return (flushed: 0, remaining: pending.length);
    }
    _syncing = true;
    var flushed = 0;
    try {
      final queue = (await listPending()).toList();
      if (queue.isEmpty) return (flushed: 0, remaining: 0);

      final remaining = <OfflineMutation>[];
      final conflicts = (await listConflicts()).toList();
      var abortedForNetwork = false;
      for (var i = 0; i < queue.length; i++) {
        final item = queue[i];
        if (abortedForNetwork) {
          remaining.add(item);
          continue;
        }
        try {
          await _dioReader().request<dynamic>(
            item.path,
            data: item.data,
            options: Options(
              method: item.method,
              headers: {'X-Idempotency-Key': item.id},
            ),
          );
          flushed++;
        } on DioException catch (e) {
          final status = e.response?.statusCode ?? 0;
          if (_isNetworkFailure(e)) {
            abortedForNetwork = true;
            remaining.add(item.copyWith(retryCount: item.retryCount + 1));
          } else if (status == 409 || status == 412) {
            final serverMsg = (e.response?.data is Map)
                ? '${(e.response?.data as Map)['error'] ?? (e.response?.data as Map)['message'] ?? 'Server record changed'}'
                : 'Server record changed (HTTP $status)';
            conflicts.add(
              OfflineSyncConflict(
                mutation: item,
                statusCode: status,
                serverMessage: serverMsg,
                detectedAtIso: DateTime.now().toUtc().toIso8601String(),
              ),
            );
          } else if (status >= 500 && item.retryCount < 5) {
            remaining.add(item.copyWith(retryCount: item.retryCount + 1));
          }
          // Non-conflict 4xx validation errors are dropped so they don't block the queue.
        }
      }
      await _saveQueue(remaining);
      await _saveConflicts(conflicts);
      return (flushed: flushed, remaining: remaining.length);
    } finally {
      _syncing = false;
    }
  }

  Future<List<OfflineSyncConflict>> listConflicts() async {
    final prefs = await _prefsLoader();
    final raw = prefs.getString(_conflictsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => OfflineSyncConflict.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Resolves a sync conflict by re-enqueuing the local payload with force-overwrite.
  Future<void> resolveConflictKeepLocal(String mutationId) async {
    final conflicts = (await listConflicts()).toList();
    final idx = conflicts.indexWhere((c) => c.mutation.id == mutationId);
    if (idx < 0) return;
    final hit = conflicts.removeAt(idx);
    await _saveConflicts(conflicts);
    final payload = hit.mutation.data is Map
        ? {...Map<String, dynamic>.from(hit.mutation.data as Map), 'forceOverwrite': true}
        : hit.mutation.data;
    await enqueue(method: hit.mutation.method, path: hit.mutation.path, data: payload);
  }

  /// Resolves a sync conflict by discarding the conflicting offline mutation.
  Future<void> resolveConflictDiscardLocal(String mutationId) async {
    final conflicts = (await listConflicts()).where((c) => c.mutation.id != mutationId).toList();
    await _saveConflicts(conflicts);
  }

  Future<void> _saveQueue(List<OfflineMutation> items) async {
    final prefs = await _prefsLoader();
    await prefs.setString(_queueKey, jsonEncode(items.map((e) => e.toJson()).toList()));
    if (!_pendingCountController.isClosed) {
      _pendingCountController.add(items.length);
    }
  }

  Future<void> _saveConflicts(List<OfflineSyncConflict> items) async {
    final prefs = await _prefsLoader();
    await prefs.setString(_conflictsKey, jsonEncode(items.map((e) => e.toJson()).toList()));
    if (!_conflictCountController.isClosed) {
      _conflictCountController.add(items.length);
    }
  }

  static bool _isNetworkFailure(DioException e) =>
      e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout;

  void dispose() {
    _connectivitySub?.cancel();
    _pendingCountController.close();
    _conflictCountController.close();
  }
}

final Provider<OfflineSyncService> offlineSyncServiceProvider = Provider<OfflineSyncService>((ref) {
  final service = OfflineSyncService(
    prefsLoader: SharedPreferences.getInstance,
    dioReader: () => ref.read(dioProvider),
    connectivity: ref.read(connectivityServiceProvider),
  );
  service.startAutoSync();
  ref.onDispose(service.dispose);
  return service;
});

final pendingOfflineSyncCountProvider = StreamProvider<int>((ref) async* {
  final service = ref.watch(offlineSyncServiceProvider);
  yield (await service.listPending()).length;
  yield* service.watchPendingCount();
});

final pendingOfflineConflictsProvider = StreamProvider<int>((ref) async* {
  final service = ref.watch(offlineSyncServiceProvider);
  yield (await service.listConflicts()).length;
  yield* service.watchConflictCount();
});
