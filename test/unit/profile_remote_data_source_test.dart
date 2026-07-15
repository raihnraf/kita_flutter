import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/error/app_exception.dart';
import 'package:kita_flutter/core/network/api_client.dart';
import 'package:kita_flutter/features/profile/data/datasources/profile_remote_data_source.dart';
import 'package:mocktail/mocktail.dart';

class MockApiClient extends Mock implements ApiClient {}
class MockDio extends Mock implements Dio {}

void main() {
  late ProfileRemoteDataSourceImpl dataSource;
  late MockApiClient apiClient;
  late MockDio dio;

  setUpAll(() {
    registerFallbackValue(ApiService.identity);
    registerFallbackValue(Uri());
  });

  setUp(() {
    apiClient = MockApiClient();
    dio = MockDio();
    when(() => apiClient.dio).thenReturn(dio);
    when(() => apiClient.resolve(any(), any())).thenReturn(Uri.parse('https://example.com/api/v1/users/me'));
    dataSource = ProfileRemoteDataSourceImpl(apiClient: apiClient);
  });

  group('ProfileRemoteDataSource', () {
    test('getProfile returns ProfileUserDTO on success', () async {
      final responseData = {
        'success': true,
        'data': {
          'full_name': 'Raihan',
          'email': 'raihan@mail.com',
          'active_loans_count': 2,
        }
      };

      when(() => dio.getUri<dynamic>(any())).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '/api/v1/users/me'),
          data: responseData,
          statusCode: 200,
        ),
      );

      final result = await dataSource.getProfile();

      expect(result.fullName, 'Raihan');
      expect(result.email, 'raihan@mail.com');
      expect(result.activeLoansCount, 2);
    });

    test('getProfile throws NetworkException on timeout', () async {
      when(() => dio.getUri<dynamic>(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/users/me'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      expect(
        () => dataSource.getProfile(),
        throwsA(isA<NetworkException>()),
      );
    });

    test('getProfile throws ServerException on 500 error', () async {
      when(() => dio.getUri<dynamic>(any())).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/api/v1/users/me'),
          response: Response(
            requestOptions: RequestOptions(path: '/api/v1/users/me'),
            statusCode: 500,
            data: {'message': 'Internal Server Error'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(
        () => dataSource.getProfile(),
        throwsA(isA<ServerException>().having((e) => e.message, 'message', 'Internal Server Error')),
      );
    });
  });
}
