import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../dto/profile_user_dto.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileUserDTO> getProfile();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<ProfileUserDTO> getProfile() async {
    try {
      final uri = apiClient.resolve(ApiService.identity, '/api/v1/users/me');
      final response = await apiClient.dio.getUri(uri);
      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] as Map<String, dynamic>;
      return ProfileUserDTO.fromJson(data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal memuat profil'),
      );
    }
  }
}
