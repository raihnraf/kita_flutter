import 'dart:async';

import 'package:dio/dio.dart';

import '../../features/auth/data/dto/auth_token_dto.dart';
import '../error/app_exception.dart';
import '../storage/secure_storage_service.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required SecureStorageService storageService,
  })  : _storageService = storageService;

  final SecureStorageService _storageService;

  Future<AuthTokenDTO>? _refreshFuture;
  Future<AuthTokenDTO> Function(String refreshToken)? _tokenRefreshHandler;

  set tokenRefreshHandler(Future<AuthTokenDTO> Function(String refreshToken) handler) {
    _tokenRefreshHandler = handler;
  }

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
  ) {
    final path = options.path;
    if (path.contains('/api/v1/auth/token') || path.contains('/api/v1/auth/register')) {
      return handler.next(options);
    }

    _storageService.readAccessToken().then((token) {
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      handler.next(options);
    }).catchError((dynamic _) {
      handler.next(options);
    });
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      final requestOptions = err.requestOptions;

      if (requestOptions.path.contains('/api/v1/auth/token')) {
        return handler.next(err);
      }

      final requestToken = requestOptions.headers['Authorization']
          ?.toString()
          .replaceFirst('Bearer ', '')
          .trim();

      _storageService.readAccessToken().then((currentAccessToken) {
        if (currentAccessToken != null &&
            currentAccessToken.isNotEmpty &&
            currentAccessToken != requestToken) {
          // Token has already been refreshed by another request in the queue.
          // Retry immediately with the new access token.
          requestOptions.headers['Authorization'] = 'Bearer $currentAccessToken';
          _refreshDio.requestUri(
            requestOptions.uri,
            data: requestOptions.data,
            options: Options(
              method: requestOptions.method,
              headers: requestOptions.headers,
              contentType: requestOptions.contentType,
            ),
          ).then((responseRetry) {
            handler.resolve(responseRetry);
          }).catchError((dynamic e) {
            handler.next(err);
          });
          return;
        }

        _storageService.readRefreshToken().then((refreshToken) {
          if (refreshToken == null || refreshToken.isEmpty) {
            _storageService.clearSession().then((_) {
              handler.next(err);
            });
            return;
          }

          _refreshOrReuse(refreshToken).then((newAccessToken) {
            requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
            _refreshDio.requestUri(
              requestOptions.uri,
              data: requestOptions.data,
              options: Options(
                method: requestOptions.method,
                headers: requestOptions.headers,
                contentType: requestOptions.contentType,
              ),
            ).then((responseRetry) {
              handler.resolve(responseRetry);
            }).catchError((dynamic e) {
              handler.next(err);
            });
          }).catchError((dynamic e) {
            if (e is NetworkException) {
              handler.next(err);
            } else {
              _storageService.clearSession().then((_) {
                handler.next(err);
              });
            }
          });
        }).catchError((dynamic e) {
          handler.next(err);
        });
      }).catchError((dynamic e) {
        handler.next(err);
      });
      return;
    }

    handler.next(err);
  }

  Future<String> _refreshOrReuse(String refreshToken) async {
    if (_refreshFuture != null) {
      final tokenDto = await _refreshFuture!;
      return tokenDto.accessToken;
    }

    final completer = Completer<AuthTokenDTO>();
    _refreshFuture = completer.future;

    try {
      if (_tokenRefreshHandler == null) {
        throw StateError('Token refresh handler not set');
      }
      final tokenDto = await _tokenRefreshHandler!(refreshToken);

      await _storageService.writeAccessToken(tokenDto.accessToken);
      final newRefreshToken = tokenDto.refreshToken;
      if (newRefreshToken != null && newRefreshToken.isNotEmpty) {
        await _storageService.writeRefreshToken(newRefreshToken);
      }

      completer.complete(tokenDto);
      return tokenDto.accessToken;
    } catch (e) {
      completer.completeError(e);
      rethrow;
    } finally {
      _refreshFuture = null;
    }
  }
}
