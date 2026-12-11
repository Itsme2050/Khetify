import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:khetify/core/services/web_storage.dart';
import 'package:khetify/core/constants/app_constants.dart';

/// Web-tailored [ApiClient] that replaces Hive-based caching with an
/// in-memory [WebStorage] cache so it can compile and run in the browser.
class WebApiClient {
  late final Dio _dio;
  late final Connectivity _connectivity;

  WebApiClient({required String baseUrl, String? apiKey}) {
    _connectivity = Connectivity();
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      queryParameters: apiKey != null ? {'appid': apiKey} : null,
    ));
    _dio.interceptors.addAll([
      _WebConnectivityInterceptor(_connectivity),
      _RetryInterceptor(dio: _dio),
    ]);
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters, bool useCache = true, String? cacheKey}) async {
    final effectiveKey = cacheKey ?? path;
    if (useCache) {
      final cached = _getFromCache(effectiveKey);
      if (cached != null) {
        return Response(requestOptions: RequestOptions(path: path), data: cached, statusCode: 200);
      }
    }
    try {
      final response = await _dio.get(path, queryParameters: queryParameters);
      if (useCache && response.statusCode == 200) _saveToCache(effectiveKey, response.data);
      return response;
    } on DioException catch (e) {
      throw _handleError(e, path);
    }
  }

  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.post(path, data: data, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e, path);
    }
  }

  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  // --- In-memory cache (via WebStorage) ---

  dynamic _getFromCache(String key) {
    try {
      final box = WebStorage.box('settings');
      final stored = box['cache_$key'] as String?;
      if (stored == null) return null;
      final decoded = jsonDecode(stored) as Map<String, dynamic>;
      final cachedAt = DateTime.parse(decoded['cachedAt'] as String);
      if (cachedAt.isAfter(DateTime.now().subtract(Duration(days: AppConstants.cacheExpiryDays)))) {
        return jsonDecode(decoded['data'] as String);
      }
      box.remove('cache_$key');
    } catch (_) {}
    return null;
  }

  void _saveToCache(String key, dynamic data) {
    final cacheData = jsonEncode({
      'data': data is String ? data : jsonEncode(data),
      'cachedAt': DateTime.now().toIso8601String(),
    });
    WebStorage.set('settings', 'cache_$key', cacheData);
  }

  ApiException _handleError(DioException e, String path) {
    final msg = switch (e.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout
          => 'Connection timed out. Check your internet. 📡',
      DioExceptionType.connectionError => 'No internet connection. Working offline. 📴',
      DioExceptionType.badResponse => e.response?.statusMessage ?? 'Unknown server error',
      _ => 'Something went wrong. Please try again.',
    };
    return ApiException(message: msg, statusCode: e.response?.statusCode, endpoint: path);
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? endpoint;
  ApiException({required this.message, this.statusCode, this.endpoint});
  @override
  String toString() => 'ApiException($statusCode): $message';
  String get friendlyMessage => statusCode == null || statusCode! >= 500
      ? 'Server issue. Please try again later.'
      : statusCode == 401 || statusCode == 403
          ? 'Authentication issue. Please check your settings.'
          : statusCode == 404 ? 'Data not found.' : statusCode == 429
              ? 'Too many requests. Please wait.' : message;
}

class _WebConnectivityInterceptor extends Interceptor {
  final Connectivity _c;
  _WebConnectivityInterceptor(this._c);
  @override
  void onRequest(RequestOptions o, RequestInterceptorHandler h) async {
    final r = await _c.checkConnectivity();
    if (r.contains(ConnectivityResult.none)) {
      return h.reject(DioException(requestOptions: o, type: DioExceptionType.connectionError, error: 'No internet'));
    }
    h.next(o);
  }
}

class _RetryInterceptor extends Interceptor {
  final Dio dio;
  static const int maxRetries = 2;
  _RetryInterceptor({required this.dio});
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err)) {
      for (int i = 0; i < maxRetries; i++) {
        try {
          await Future.delayed(Duration(seconds: (i + 1) * 2));
          final response = await dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (_) { continue; }
      }
    }
    handler.next(err);
  }
  bool _shouldRetry(DioException err) =>
      err.type == DioExceptionType.connectionTimeout ||
      err.type == DioExceptionType.receiveTimeout ||
      err.type == DioExceptionType.connectionError ||
      (err.response != null && err.response!.statusCode! >= 500);
}
