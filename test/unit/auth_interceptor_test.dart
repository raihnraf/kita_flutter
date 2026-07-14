import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/network/auth_interceptor.dart';
import 'package:kita_flutter/core/storage/secure_storage_service.dart';
import 'package:dio/dio.dart';
import 'package:kita_flutter/core/network/backend_environment.dart';
import 'package:mocktail/mocktail.dart';

class MockSecureStorageService extends Mock implements SecureStorageService {}
class MockRequestInterceptorHandler extends Mock
    implements RequestInterceptorHandler {}

void main() {
  late MockSecureStorageService storageService;
  late AuthInterceptor interceptor;

  setUp(() {
    storageService = MockSecureStorageService();
    interceptor = AuthInterceptor(
      storageService: storageService,
      environment: const BackendEnvironment(),
    );
  });

  test('adds Authorization header when token exists', () async {
    when(() => storageService.readAccessToken())
        .thenAnswer((_) async => 'test-token-abc');

    final options = RequestOptions(path: '/api/v1/books');
    final handler = MockRequestInterceptorHandler();

    interceptor.onRequest(options, handler);
    await Future.delayed(Duration.zero);

    expect(options.headers['Authorization'], 'Bearer test-token-abc');
    verify(() => handler.next(options)).called(1);
  });

  test('does not add Authorization header when no token', () async {
    when(() => storageService.readAccessToken())
        .thenAnswer((_) async => null);

    final options = RequestOptions(path: '/api/v1/books');
    final handler = MockRequestInterceptorHandler();

    interceptor.onRequest(options, handler);
    await Future.delayed(Duration.zero);

    expect(options.headers.containsKey('Authorization'), isFalse);
    verify(() => handler.next(options)).called(1);
  });

  test('does not add Authorization header when token is empty', () async {
    when(() => storageService.readAccessToken())
        .thenAnswer((_) async => '');

    final options = RequestOptions(path: '/api/v1/books');
    final handler = MockRequestInterceptorHandler();

    interceptor.onRequest(options, handler);
    await Future.delayed(Duration.zero);

    expect(options.headers.containsKey('Authorization'), isFalse);
    verify(() => handler.next(options)).called(1);
  });
}
