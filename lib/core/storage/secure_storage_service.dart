import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  const SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const accessTokenKey = 'access_token';
  static const refreshTokenKey = 'refresh_token';

  final FlutterSecureStorage _storage;

  Future<String?> readAccessToken() {
    return _storage.read(key: accessTokenKey);
  }

  Future<String?> readRefreshToken() {
    return _storage.read(key: refreshTokenKey);
  }

  Future<void> writeAccessToken(String value) {
    return _storage.write(key: accessTokenKey, value: value);
  }

  Future<void> writeRefreshToken(String value) {
    return _storage.write(key: refreshTokenKey, value: value);
  }

  Future<void> clearSession() {
    return _storage.deleteAll();
  }
}
