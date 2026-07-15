import 'package:dio/dio.dart';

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
  AuthRemoteDataSourceImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<AuthTokenDTO> login({
    required String email,
    required String password,
  }) async {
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
  }

  @override
  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final uri = apiClient.resolve(ApiService.identity, '/api/v1/auth/register');

    await apiClient.dio.postUri(
      uri,
      data: {
        'full_name': fullName,
        'email': email,
        'password': password,
      },
    );
  }

  @override
  Future<AuthTokenDTO> refreshToken(String refreshToken) async {
    final uri = apiClient.resolve(ApiService.identity, '/api/v1/auth/token');

    final response = await apiClient.dio.postUri(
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
  }

  @override
  Future<void> logout(String refreshToken) async {
    final uri = apiClient.resolve(ApiService.identity, '/api/v1/auth/logout');

    await apiClient.dio.postUri(
      uri,
      data: {'refresh_token': refreshToken},
    );
  }

  @override
  Future<void> validateToken() async {
    final uri = apiClient.resolve(ApiService.identity, '/api/v1/users/me');
    await apiClient.dio.getUri(uri);
  }
}
