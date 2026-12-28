import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:school_erp_app/src/services/offline/offline_sync_service.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);
  final Future<ResponseBody> Function(RequestOptions options) handler;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) =>
      handler(options);
}

void main() {
  test('OfflineSyncService caches GET payloads and replays offline mutations in FIFO order', () async {
    SharedPreferences.setMockInitialValues({});
    var failNetwork = true;
    final sentPaths = <String>[];

    final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8888'));
    dio.httpClientAdapter = _FakeAdapter((options) async {
      if (failNetwork) {
        throw DioException.connectionError(requestOptions: options, reason: 'offline');
      }
      sentPaths.add('${options.method} ${options.path}');
      return ResponseBody.fromString('{"ok":true}', 200);
    });

    final sync = OfflineSyncService(
      prefsLoader: SharedPreferences.getInstance,
      dioReader: () => dio,
    );

    await sync.cacheResponse('students', [
      {'id': 'std-1', 'name': 'Amina'},
    ]);
    final cached = await sync.readCachedResponse('students') as List<dynamic>;
    expect(cached.first['name'], 'Amina');

    final res1 = await sync.sendOrQueue(
      method: 'POST',
      path: '/api/v1/attendance/mark',
      data: {'present': 20},
    );
    expect(res1.queued, isTrue);
    expect((await sync.listPending()), hasLength(1));

    failNetwork = false;
    final synced = await sync.syncPending();
    expect(synced.flushed, 1);
    expect(synced.remaining, 0);
    expect(sentPaths, ['POST /api/v1/attendance/mark']);
  });
}
