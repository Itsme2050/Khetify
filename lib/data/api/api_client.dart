import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:khetify/core/constants/app_constants.dart';
import 'package:khetify/core/services/storage.dart';

/// Custom exception for API errors with user-friendly messages
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? endpoint;

  ApiException({
    required this.message,
    this.statusCode,
    this.endpoint,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';

  /// Returns a user-friendly message for farmers
  String get friendlyMessage {
    if (statusCode == null || statusCode! >= 500) {
      return 'Server issue. Please try again later.';
    }
    if (statusCode == 401 || statusCode == 403) {
      return 'Authentication issue. Please check your settings.';
    }
    if (statusCode == 404) {
      return 'Data not found. Please try a different search.';
    }
    if (statusCode == 429) {
      return 'Too many requests. Please wait a moment.';
    }
    return message;
  }
}

/// Central API client wrapping Dio with interceptors
class ApiClient {
  late final Dio _dio;
  late final Connectivity _connectivity;

  ApiClient({
    required String baseUrl,
    String? apiKey,
  }) {
    _connectivity = Connectivity();

    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        queryParameters: apiKey != null ? {'appid': apiKey} : null,
      ),
    );

    _dio.interceptors.addAll([
      _ConnectivityInterceptor(_connectivity),
      _RetryInterceptor(dio: _dio),
      _LoggingInterceptor(),
    ]);
  }

  /// GET request with optional caching
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool useCache = true,
    String? cacheKey,
  }) async {
    final effectiveCacheKey = cacheKey ?? path;

    // Try cache first
    if (useCache) {
      final cached = _getFromCache(effectiveCacheKey);
      if (cached != null) {
        return Response(
          requestOptions: RequestOptions(path: path),
          data: cached,
          statusCode: 200,
        );
      }
    }

    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );

      // Cache the response
      if (useCache && response.statusCode == 200) {
        _saveToCache(effectiveCacheKey, response.data);
      }

      return response;
    } on DioException catch (e) {
      throw _handleDioError(e, path);
    }
  }

  /// POST request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );
    } on DioException catch (e) {
      throw _handleDioError(e, path);
    }
  }

  /// Check if device is connected to internet
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return !result.contains(ConnectivityResult.none);
  }

  // --- Cache helpers (stored as JSON strings to avoid Hive TypeAdapter requirement) ---

  dynamic _getFromCache(String key) {
    try {
      final stored = Storage.get<String>(AppConstants.settingsBox, 'cache_$key');
      if (stored == null) return null;

      final decoded = jsonDecode(stored) as Map<String, dynamic>;
      final cachedAt = DateTime.parse(decoded['cachedAt'] as String);
      final expiry = DateTime.now().subtract(
        Duration(days: AppConstants.cacheExpiryDays),
      );

      if (cachedAt.isAfter(expiry)) {
        final rawData = decoded['data'] as String;
        return jsonDecode(rawData);
      }

      // Expired - remove
      Storage.delete(AppConstants.settingsBox, 'cache_$key');
    } catch (_) {}
    return null;
  }

  void _saveToCache(String key, dynamic data) {
    try {
      final cacheData = jsonEncode({
        'data': data is String ? data : jsonEncode(data),
        'cachedAt': DateTime.now().toIso8601String(),
      });
      Storage.set(AppConstants.settingsBox, 'cache_$key', cacheData);
    } catch (_) {}
  }

  // --- Error handling ---

  ApiException _handleDioError(DioException e, String path) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Connection timed out. Check your internet. 📡',
          statusCode: null,
          endpoint: path,
        );
      case DioExceptionType.connectionError:
        return ApiException(
          message: 'No internet connection. Working offline. 📴',
          statusCode: null,
          endpoint: path,
        );
      case DioExceptionType.badResponse:
        return ApiException(
          message: e.response?.statusMessage ?? 'Unknown server error',
          statusCode: e.response?.statusCode,
          endpoint: path,
        );
      default:
        return ApiException(
          message: 'Something went wrong. Please try again.',
          endpoint: path,
        );
    }
  }
}

/// Interceptor that checks connectivity before requests
class _ConnectivityInterceptor extends Interceptor {
  final Connectivity _connectivity;

  _ConnectivityInterceptor(this._connectivity);

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final result = await _connectivity.checkConnectivity();
    if (result.contains(ConnectivityResult.none)) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          error: 'No internet connection',
        ),
      );
    }
    handler.next(options);
  }
}

/// Interceptor that retries failed requests (up to 2 retries)
class _RetryInterceptor extends Interceptor {
  final Dio dio;
  final int maxRetries = 2;

  _RetryInterceptor({required this.dio});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (_shouldRetry(err)) {
      for (int i = 0; i < maxRetries; i++) {
        try {
          await Future.delayed(Duration(seconds: (i + 1) * 2));
          final response = await dio.fetch(err.requestOptions);
          return handler.resolve(response);
        } catch (_) {
          continue;
        }
      }
    }
    handler.next(err);
  }

  bool _shouldRetry(DioException err) {
    return err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError ||
        (err.response != null && err.response!.statusCode! >= 500);
  }
}

/// Logging interceptor for debug builds
class _LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // In production, use a proper logger
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}
