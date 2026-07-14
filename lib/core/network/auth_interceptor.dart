import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';
import 'backend_environment.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required SecureStorageService storageService,
    required BackendEnvironment environment,
  })  : _storageService = storageService,
        _environment = environment;

  final SecureStorageService _storageService;
  final BackendEnvironment _environment;

  late final _refreshDio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 15),
    headers: const {'Accept': 'application/json'},
  ));

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    // Skip token injection for login/register endpoints
    if (path.contains('/api/v1/auth/token') || path.contains('/api/v1/auth/register')) {
      return handler.next(options);
    }

    final token = await _storageService.readAccessToken();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      final requestOptions = err.requestOptions;

      // If the error was already from a token request, don't try to refresh (prevents infinite loop)
      if (requestOptions.path.contains('/api/v1/auth/token')) {
        return handler.next(err);
      }

      final refreshToken = await _storageService.readRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        // No refresh token available, session is dead. Clear session.
        await _storageService.clearSession();
        return handler.next(err);
      }

      try {
        final refreshUri = _environment.identityBaseUri.replace(path: '/api/v1/auth/token');

        final response = await _refreshDio.postUri(
          refreshUri,
          data: {
            'grant_type': 'refresh_token',
            'refresh_token': refreshToken,
          },
          options: Options(
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
          ),
        );

        final data = response.data as Map<String, dynamic>;
        final newAccessToken = data['access_token'] as String;
        final newRefreshToken = data['refresh_token'] as String?;

        await _storageService.writeAccessToken(newAccessToken);
        if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
          await _storageService.writeRefreshToken(newRefreshToken);
        }

        // Retry the original request with the new token
        requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

        // Re-execute request using a clean request call to avoid looping back to interceptor onError
        final responseRetry = await _refreshDio.requestUri(
          requestOptions.uri,
          data: requestOptions.data,
          options: Options(
            method: requestOptions.method,
            headers: requestOptions.headers,
            contentType: requestOptions.contentType,
          ),
        );

        return handler.resolve(responseRetry);
      } catch (e) {
        // Refresh failed, clear session
        await _storageService.clearSession();
        return handler.next(err);
      }
    }

    handler.next(err);
  }
}
