import 'package:dio/dio.dart';

import '../logger/app_logger.dart';
import 'api_exception.dart';

typedef TokenProvider = Future<String?> Function();

typedef TokenRefreshCallback = Future<String?> Function();

/// Reusable, configurable HTTP client built on top of [Dio].
///
/// Features:
/// - GET, POST, PUT, PATCH, DELETE helpers
/// - Automatic Authorization Bearer header injection
/// - Optional 401 token refresh with single retry guard
/// - File upload & download
/// - Request/response/error logging via [AppLogger]
/// - Standardized [ApiException] error mapping
class ApiClient {
  ApiClient({
    String baseUrl = '',
    Duration connectTimeout = const Duration(seconds: 30),
    Duration receiveTimeout = const Duration(seconds: 30),
    Duration sendTimeout = const Duration(seconds: 30),
    Map<String, dynamic>? defaultHeaders,
    bool enableLogging = true,
    TokenProvider? tokenProvider,
    TokenRefreshCallback? onTokenRefresh,
    List<Interceptor>? interceptors,
    Dio? dio,
  }) : _enableLogging = enableLogging,
       _tokenProvider = tokenProvider,
       _onTokenRefresh = onTokenRefresh,
       _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: baseUrl,
               connectTimeout: connectTimeout,
               receiveTimeout: receiveTimeout,
               sendTimeout: sendTimeout,
               headers: {
                 'Content-Type': 'application/json',
                 'Accept': 'application/json',
                 ...?defaultHeaders,
               },
             ),
           ) {
    _setupInterceptors(interceptors);
  }

  final Dio _dio;
  final bool _enableLogging;
  final TokenProvider? _tokenProvider;
  final TokenRefreshCallback? _onTokenRefresh;

  static const String _retriedFlag = '_bfk_retried';

  /// Underlying [Dio] instance for advanced customization if needed.
  Dio get dio => _dio;

  void _setupInterceptors(List<Interceptor>? customInterceptors) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (_tokenProvider != null &&
              !options.headers.containsKey('Authorization')) {
            final token = await _tokenProvider();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }

          options.extra['_bfk_start_ms'] =
              DateTime.now().millisecondsSinceEpoch;

          if (_enableLogging) {
            AppLogger.apiRequest(
              method: options.method,
              url: options.uri.toString(),
              headers: options.headers,
              queryParameters: options.queryParameters,
              body: options.data,
            );
          }

          handler.next(options);
        },
        onResponse: (response, handler) {
          if (_enableLogging) {
            final startMs =
                response.requestOptions.extra['_bfk_start_ms'] as int?;
            final durationMs = startMs != null
                ? DateTime.now().millisecondsSinceEpoch - startMs
                : null;

            AppLogger.apiResponse(
              method: response.requestOptions.method,
              url: response.requestOptions.uri.toString(),
              statusCode: response.statusCode,
              data: response.data,
              durationMs: durationMs,
            );
          }

          handler.next(response);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final alreadyRetried =
              error.requestOptions.extra[_retriedFlag] == true;

          if (statusCode == 401 && _onTokenRefresh != null && !alreadyRetried) {
            try {
              final newToken = await _onTokenRefresh();
              if (newToken != null && newToken.isNotEmpty) {
                final requestOptions = error.requestOptions;
                requestOptions.headers['Authorization'] = 'Bearer $newToken';
                requestOptions.extra[_retriedFlag] = true;

                final retryResponse = await _dio.fetch<dynamic>(requestOptions);
                return handler.resolve(retryResponse);
              }
            } catch (refreshError, stackTrace) {
              if (_enableLogging) {
                AppLogger.error(
                  'Token refresh failed',
                  error: refreshError,
                  stackTrace: stackTrace,
                );
              }
            }
          }

          if (_enableLogging) {
            AppLogger.error(
              'API ERROR [${error.response?.statusCode ?? error.type.name}] '
              '${error.requestOptions.method} ${error.requestOptions.uri}',
              error: error.response?.data ?? error.message,
              stackTrace: error.stackTrace,
            );
          }

          handler.next(error);
        },
      ),
    );

    if (customInterceptors != null && customInterceptors.isNotEmpty) {
      _dio.interceptors.addAll(customInterceptors);
    }
  }

  /// Performs a GET request.
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Performs a POST request.
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Performs a PUT request.
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Performs a PATCH request.
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Performs a DELETE request.
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  /// Uploads a multipart [FormData] payload.
  Future<Response<T>> uploadFile<T>(
    String path, {
    required FormData formData,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
  }) async {
    return post<T>(
      path,
      data: formData,
      queryParameters: queryParameters,
      options: (options ?? Options()).copyWith(
        contentType: 'multipart/form-data',
      ),
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
    );
  }

  /// Downloads a file from [urlPath] and saves it to [savePath].
  Future<Response<dynamic>> downloadFile(
    String urlPath,
    String savePath, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      return await _dio.download(
        urlPath,
        savePath,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}
