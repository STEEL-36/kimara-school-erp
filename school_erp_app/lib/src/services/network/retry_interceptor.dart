import 'package:dio/dio.dart';

/// Retries idempotent requests once on connection timeouts (API cold start / restart).
class RetryInterceptor extends Interceptor {
  RetryInterceptor({this.maxRetries = 2, this.delay = const Duration(milliseconds: 800)});

  final int maxRetries;
  final Duration delay;

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final shouldRetry = _shouldRetry(err);
    final retryCount = err.requestOptions.extra['retryCount'] as int? ?? 0;
    if (!shouldRetry || retryCount >= maxRetries) {
      handler.next(err);
      return;
    }

    await Future<void>.delayed(delay * (retryCount + 1));
    final dio = Dio(
      BaseOptions(
        baseUrl: err.requestOptions.baseUrl,
        connectTimeout: err.requestOptions.connectTimeout,
        receiveTimeout: err.requestOptions.receiveTimeout,
        headers: Map<String, dynamic>.from(err.requestOptions.headers),
      ),
    );
    try {
      final response = await dio.fetch<dynamic>(
        err.requestOptions.copyWith(
          extra: {...err.requestOptions.extra, 'retryCount': retryCount + 1},
        ),
      );
      handler.resolve(response);
    } catch (e) {
      if (e is DioException) {
        handler.next(e);
      } else {
        handler.next(err);
      }
    }
  }

  bool _shouldRetry(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.unknown) {
      final method = err.requestOptions.method.toUpperCase();
      return method == 'GET' || method == 'HEAD';
    }
    return false;
  }
}
