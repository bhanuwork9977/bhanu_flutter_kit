import 'package:bhanu_flutter_kit/bhanu_flutter_kit.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('injects Authorization header from tokenProvider', () async {
    String? capturedAuth;

    final client = ApiClient(
      baseUrl: 'https://api.example.com',
      enableLogging: false,
      tokenProvider: () async => 'secret-token',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            capturedAuth = options.headers['Authorization'] as String?;
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: 200,
                data: {'ok': true},
              ),
            );
          },
        ),
      ],
    );

    final response = await client.get('/profile');
    expect(capturedAuth, equals('Bearer secret-token'));
    expect((response.data as Map)['ok'], isTrue);
  });

  test('maps DioException 404 to ApiException.notFound', () async {
    final client = ApiClient(
      baseUrl: 'https://api.example.com',
      enableLogging: false,
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response(
                  requestOptions: options,
                  statusCode: 404,
                  data: {'message': 'User not found'},
                ),
              ),
            );
          },
        ),
      ],
    );

    expect(
      () => client.get('/users/999'),
      throwsA(
        isA<ApiException>()
            .having((e) => e.type, 'type', ApiErrorType.notFound)
            .having((e) => e.statusCode, 'statusCode', 404)
            .having((e) => e.message, 'message', 'User not found'),
      ),
    );
  });

  test('ApiException maps timeout and connectionError correctly', () {
    final requestOptions = RequestOptions(path: '/test');

    final timeoutException = ApiException.fromDioException(
      DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionTimeout,
      ),
    );
    expect(timeoutException.type, equals(ApiErrorType.timeout));

    final noInternetException = ApiException.fromDioException(
      DioException(
        requestOptions: requestOptions,
        type: DioExceptionType.connectionError,
      ),
    );
    expect(noInternetException.type, equals(ApiErrorType.noInternet));
  });
}
