import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  static const accessTokenKey = 'access_token';
  static const refreshTokenKey = 'refresh_token';

  final FlutterSecureStorage _storage;
  final _sessionExpiredController = StreamController<void>.broadcast();

  Stream<void> get onSessionExpired => _sessionExpiredController.stream;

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

  Future<void> clearSession() async {
    await _storage.deleteAll();
    _sessionExpiredController.add(null);
  }

  Future<void> dispose() async {
    await _sessionExpiredController.close();
  }
}
