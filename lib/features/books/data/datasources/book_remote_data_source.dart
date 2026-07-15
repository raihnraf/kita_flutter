import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../dto/book_dto.dart';

abstract class BookRemoteDataSource {
  Future<({List<BookDTO> books, int total})> getBooks({
    String? query,
    String? category,
    int page = 1,
    int perPage = 20,
  });

  Future<BookDTO> getBookById(String id);
  Future<int> getAvailability(String id);
}

class BookRemoteDataSourceImpl implements BookRemoteDataSource {
  BookRemoteDataSourceImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<({List<BookDTO> books, int total})> getBooks({
    String? query,
    String? category,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (query != null && query.isNotEmpty) {
        queryParams['search'] = query;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }

      final uri = apiClient.resolve(
        ApiService.books,
        '/api/v1/books',
        queryParameters: queryParams,
      );

      final response = await apiClient.dio.getUri(uri);

      final raw = response.data;
      final List<dynamic> items;
      final int total;

      if (raw is List) {
        items = raw;
        total = raw.length;
      } else if (raw is Map<String, dynamic>) {
        items = (raw['data'] ?? raw['books'] ?? raw['items'] ?? []) as List<dynamic>;
        total = (raw['total'] ?? raw['count'] ?? items.length) as int;
      } else {
        items = [];
        total = 0;
      }

      final books = items
          .map((e) => BookDTO.fromJson(e as Map<String, dynamic>))
          .toList();

      return (books: books, total: total);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            'Gagal memuat katalog buku',
      );
    }
  }

  @override
  Future<BookDTO> getBookById(String id) async {
    try {
      final uri = apiClient.resolve(ApiService.books, '/api/v1/books/$id');

      final response = await apiClient.dio.getUri(uri);

      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] as Map<String, dynamic>;
      return BookDTO.fromJson(data);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      if (e.response?.statusCode == 404) {
        throw const ServerException('Buku tidak ditemukan');
      }
      throw ServerException(
        e.response?.data?['message'] as String? ??
            'Gagal memuat detail buku',
      );
    }
  }

  @override
  Future<int> getAvailability(String id) async {
    try {
      final uri = apiClient.resolve(
        ApiService.books,
        '/api/v1/books/$id/availability',
      );

      final response = await apiClient.dio.getUri(uri);

      final data = response.data as Map<String, dynamic>;
      return data['stock'] as int? ?? data['available'] as int? ?? 0;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw const ServerException('Gagal memeriksa ketersediaan buku');
    }
  }
}
