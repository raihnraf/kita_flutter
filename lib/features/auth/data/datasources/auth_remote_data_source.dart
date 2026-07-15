import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../dto/auth_token_dto.dart';

abstract class AuthRemoteDataSource {
  Future<AuthTokenDTO> login({
    required String email,
    required String password,
  });

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthTokenDTO> refreshToken(String refreshToken);

  Future<void> logout(String refreshToken);

  Future<void> validateToken();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({
    required this.apiClient,
    Dio? refreshDio,
  }) : _refreshDio = refreshDio ?? Dio(BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          headers: const {'Accept': 'application/json'},
        ));

  final ApiClient apiClient;
  final Dio _refreshDio;

  @override
  Future<AuthTokenDTO> login({
    required String email,
    required String password,
  }) async {
    try {
      final uri = apiClient.resolve(ApiService.identity, '/api/v1/auth/token');

      final response = await apiClient.dio.postUri(
        uri,
        data: {
          'grant_type': 'password',
          'email': email,
          'password': password,
        },
        options: Options(
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] as Map<String, dynamic>;
      return AuthTokenDTO.fromJson(data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      if (e.response?.statusCode == 401) {
        throw const AuthException('Email atau kata sandi salah');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal masuk ke akun'),
      );
    }
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final uri = apiClient.resolve(ApiService.identity, '/api/v1/auth/register');

      await apiClient.dio.postUri(
        uri,
        data: {
          'full_name': fullName,
          'email': email,
          'password': password,
        },
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal membuat akun'),
      );
    }
  }

  @override
  Future<AuthTokenDTO> refreshToken(String refreshToken) async {
    try {
      final uri = apiClient.resolve(ApiService.identity, '/api/v1/auth/token');

      final response = await _refreshDio.postUri(
        uri,
        data: {
          'grant_type': 'refresh_token',
          'refresh_token': refreshToken,
        },
        options: Options(
          headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        ),
      );

      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] as Map<String, dynamic>;
      return AuthTokenDTO.fromJson(data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal memperbarui sesi'),
      );
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      final uri = apiClient.resolve(ApiService.identity, '/api/v1/auth/logout');

      await apiClient.dio.postUri(
        uri,
        data: {'refresh_token': refreshToken},
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal keluar dari akun'),
      );
    }
  }

  @override
  Future<void> validateToken() async {
    try {
      final uri = apiClient.resolve(ApiService.identity, '/api/v1/users/me');
      await apiClient.dio.getUri(uri);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      if (e.response?.statusCode == 401) {
        throw const AuthException('Sesi telah berakhir');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal memvalidasi sesi'),
      );
    }
  }
}
