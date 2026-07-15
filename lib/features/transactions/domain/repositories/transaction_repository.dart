import '../models/transaction.dart';

abstract class TransactionRepository {
  Future<List<Loan>> getActiveLoans();
  Future<List<HistoryTransaction>> getHistory({int page = 1, int perPage = 20});

  Future<Loan> borrowBook({
    required String bookId,
    required String idempotencyKey,
  });

  Future<Loan> returnBook({
    required String transactionId,
    required String idempotencyKey,
  });

  Future<Loan> getTransactionById(String id);
}
