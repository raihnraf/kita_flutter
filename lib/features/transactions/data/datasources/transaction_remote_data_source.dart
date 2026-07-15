import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../dto/transaction_dto.dart';

abstract class TransactionRemoteDataSource {
  Future<TransactionDTO> borrowBook({
    required String bookId,
    required String idempotencyKey,
  });

  Future<TransactionDTO> returnBook({
    required String transactionId,
    required String idempotencyKey,
  });

  Future<List<TransactionDTO>> getActiveLoans();
  Future<List<TransactionDTO>> getHistory({int page = 1, int perPage = 20});
  Future<TransactionDTO> getTransactionById(String id);
}

class TransactionRemoteDataSourceImpl implements TransactionRemoteDataSource {
  TransactionRemoteDataSourceImpl({required this.apiClient});

  final ApiClient apiClient;

  @override
  Future<TransactionDTO> borrowBook({
    required String bookId,
    required String idempotencyKey,
  }) async {
    try {
      final uri = apiClient.resolve(
        ApiService.transactions,
        '/api/v1/transactions/borrow',
      );

      final response = await apiClient.dio.postUri(
        uri,
        data: {
          'book_id': bookId,
          'idempotency_key': idempotencyKey,
        },
      );

      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] as Map<String, dynamic>;
      return TransactionDTO.fromJson(data);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal meminjam buku'),
      );
    }
  }

  @override
  Future<TransactionDTO> returnBook({
    required String transactionId,
    required String idempotencyKey,
  }) async {
    try {
      final uri = apiClient.resolve(
        ApiService.transactions,
        '/api/v1/transactions/$transactionId/return',
      );

      final response = await apiClient.dio.postUri(
        uri,
        data: {'idempotency_key': idempotencyKey},
      );

      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] as Map<String, dynamic>;
      return TransactionDTO.fromJson(data);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw ServerException(
        extractErrorMessage(e, 'Gagal mengembalikan buku'),
      );
    }
  }

  @override
  Future<List<TransactionDTO>> getActiveLoans() async {
    try {
      final uri = apiClient.resolve(
        ApiService.transactions,
        '/api/v1/transactions/active',
      );

      final response = await apiClient.dio.getUri(uri);

      return _parseListResponse(response.data);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw const ServerException('Gagal memuat pinjaman aktif');
    }
  }

  @override
  Future<List<TransactionDTO>> getHistory({int page = 1, int perPage = 20}) async {
    try {
      final uri = apiClient.resolve(
        ApiService.transactions,
        '/api/v1/transactions/history',
        queryParameters: {
          'page': page,
          'per_page': perPage,
        },
      );

      final response = await apiClient.dio.getUri(uri);

      return _parseListResponse(response.data);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      throw const ServerException('Gagal memuat riwayat transaksi');
    }
  }

  @override
  Future<TransactionDTO> getTransactionById(String id) async {
    try {
      final uri = apiClient.resolve(
        ApiService.transactions,
        '/api/v1/transactions/$id',
      );

      final response = await apiClient.dio.getUri(uri);

      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] as Map<String, dynamic>;
      return TransactionDTO.fromJson(data);
    } on DioException catch (e) {
      if (_isNetworkError(e)) {
        throw const NetworkException('Gagal terhubung ke server');
      }
      if (e.response?.statusCode == 404) {
        throw const ServerException('Transaksi tidak ditemukan');
      }
      throw const ServerException('Gagal memeriksa status transaksi');
    }
  }

  List<TransactionDTO> _parseListResponse(dynamic raw) {
    final List<dynamic> items;
    if (raw is List) {
      items = raw;
    } else if (raw is Map<String, dynamic>) {
      items = (raw['data'] ?? raw['transactions'] ?? []) as List<dynamic>;
    } else {
      items = [];
    }
    return items
        .map((e) => TransactionDTO.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  bool _isNetworkError(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
  }
}
