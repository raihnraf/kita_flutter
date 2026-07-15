import 'package:dio/dio.dart';

import 'backend_environment.dart';

enum ApiService { identity, books, transactions }

class ApiClient {
  ApiClient({
    required this.environment,
    Dio? dio,
    List<Interceptor>? interceptors,
  }) : _dio = dio ?? Dio(_defaultOptions) {
    if (interceptors != null) {
      _dio.interceptors.addAll(interceptors);
    }
  }

  static final _defaultOptions = BaseOptions(
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    sendTimeout: const Duration(seconds: 15),
    headers: const {'Accept': 'application/json'},
  );

  final BackendEnvironment environment;
  final Dio _dio;

  Dio get dio => _dio;

  Uri resolve(
    ApiService service,
    String path, {
    Map<String, dynamic>? queryParameters,
  }) {
    final base = switch (service) {
      ApiService.identity => environment.identityBaseUri,
      ApiService.books => environment.bookBaseUri,
      ApiService.transactions => environment.transactionBaseUri,
    };

    final normalizedPath = path.startsWith('/') ? path : '/$path';

    final resolved = base.replace(
      path: normalizedPath,
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value?.toString()),
      ),
    );
    return resolved;
  }
}
