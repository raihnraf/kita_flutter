import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/error/app_exception.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required SecureStorageService storageService,
  })  : _remoteDataSource = remoteDataSource,
        _storageService = storageService;

  final AuthRemoteDataSource _remoteDataSource;
  final SecureStorageService _storageService;

  @override
  Stream<void> get onSessionExpired => _storageService.onSessionExpired;

  @override
  Future<bool> isAuthenticated() async {
    final token = await _storageService.readAccessToken();
    if (token == null || token.isEmpty) {
      return false;
    }
    try {
      await _remoteDataSource.validateToken();
      return true;
    } on AuthException {
      return false;
    }
  }

  @override
  Future<void> login(String email, String password) async {
    final dto = await _remoteDataSource.login(
      email: email,
      password: password,
    );

    await _storageService.writeAccessToken(dto.accessToken);
    if (dto.refreshToken != null) {
      await _storageService.writeRefreshToken(dto.refreshToken!);
    }
  }

  @override
  Future<void> register(
    String fullName,
    String email,
    String password,
  ) async {
    await _remoteDataSource.register(
      fullName: fullName,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _storageService.readRefreshToken();
    if (refreshToken != null) {
      try {
        await _remoteDataSource.logout(refreshToken);
      } catch (_) {}
    }
    await _storageService.clearSession();
  }
}
