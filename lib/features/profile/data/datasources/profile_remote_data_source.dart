import '../../../../core/network/api_client.dart';
import '../../../auth/data/dto/user_dto.dart';

abstract class ProfileRemoteDataSource {
  Future<UserDTO> getProfile();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<UserDTO> getProfile() async {
    final uri = apiClient.resolve(ApiService.identity, '/api/v1/users/me');
    final response = await apiClient.dio.getUri(uri);
    final raw = response.data as Map<String, dynamic>;
    final data = raw['data'] as Map<String, dynamic>;
    return UserDTO.fromJson(data);
  }
}
