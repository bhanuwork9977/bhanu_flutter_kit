import 'package:dio/dio.dart';

/// Categorized API error types for clean error handling across apps.
enum ApiErrorType {
  timeout,
  noInternet,
  unauthorized,
  forbidden,
  notFound,
  badRequest,
  serverError,
  cancelled,
  unknown,
}

/// Standardized exception thrown by [ApiClient] when a request fails.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
    this.data,
    this.originalError,
  });

  final String message;
  final ApiErrorType type;
  final int? statusCode;
  final dynamic data;
  final Object? originalError;

  factory ApiException.fromDioException(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiException(
          message: 'Request timed out. Please try again.',
          type: ApiErrorType.timeout,
          statusCode: statusCode,
          data: responseData,
          originalError: error,
        );

      case DioExceptionType.cancel:
        return ApiException(
          message: 'Request was cancelled.',
          type: ApiErrorType.cancelled,
          statusCode: statusCode,
          data: responseData,
          originalError: error,
        );

      case DioExceptionType.connectionError:
        return ApiException(
          message: 'No internet connection. Please check your network.',
          type: ApiErrorType.noInternet,
          statusCode: statusCode,
          data: responseData,
          originalError: error,
        );

      case DioExceptionType.badResponse:
        final serverMessage = _extractMessage(responseData);
        if (statusCode == 400 || statusCode == 422) {
          return ApiException(
            message: serverMessage ?? 'Invalid request data.',
            type: ApiErrorType.badRequest,
            statusCode: statusCode,
            data: responseData,
            originalError: error,
          );
        }
        if (statusCode == 401) {
          return ApiException(
            message: serverMessage ?? 'Unauthorized. Please log in again.',
            type: ApiErrorType.unauthorized,
            statusCode: statusCode,
            data: responseData,
            originalError: error,
          );
        }
        if (statusCode == 403) {
          return ApiException(
            message: serverMessage ?? 'Access denied.',
            type: ApiErrorType.forbidden,
            statusCode: statusCode,
            data: responseData,
            originalError: error,
          );
        }
        if (statusCode == 404) {
          return ApiException(
            message: serverMessage ?? 'Requested resource not found.',
            type: ApiErrorType.notFound,
            statusCode: statusCode,
            data: responseData,
            originalError: error,
          );
        }
        if (statusCode != null && statusCode >= 500) {
          return ApiException(
            message: serverMessage ?? 'Server error. Please try again later.',
            type: ApiErrorType.serverError,
            statusCode: statusCode,
            data: responseData,
            originalError: error,
          );
        }
        return ApiException(
          message: serverMessage ?? 'Something went wrong.',
          type: ApiErrorType.unknown,
          statusCode: statusCode,
          data: responseData,
          originalError: error,
        );

      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return ApiException(
          message: error.message ?? 'An unexpected error occurred.',
          type: ApiErrorType.unknown,
          statusCode: statusCode,
          data: responseData,
          originalError: error,
        );
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final msg = data['message'] ?? data['error'] ?? data['detail'];
      if (msg is String && msg.trim().isNotEmpty) {
        return msg.trim();
      }
    }
    if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }
    return null;
  }

  @override
  String toString() =>
      'ApiException(type: $type, statusCode: $statusCode, message: $message)';
}
