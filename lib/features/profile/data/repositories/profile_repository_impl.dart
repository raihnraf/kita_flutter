import '../../domain/models/user.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({required ProfileRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final ProfileRemoteDataSource _remoteDataSource;

  @override
  Future<User> getProfile() async {
    final dto = await _remoteDataSource.getProfile();
    return User(
      fullName: dto.fullName,
      email: dto.email,
      activeLoansCount: dto.activeLoansCount,
    );
  }
}
