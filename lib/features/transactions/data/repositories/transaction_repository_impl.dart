import '../../../books/data/dto/book_dto.dart';
import '../../../books/domain/models/book.dart';
import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_data_source.dart';
import '../dto/transaction_dto.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({required TransactionRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final TransactionRemoteDataSource _remoteDataSource;

  @override
  Future<List<Loan>> getActiveLoans() async {
    final dtos = await _remoteDataSource.getActiveLoans();
    return dtos.map(_toLoan).toList();
  }

  @override
  Future<List<HistoryTransaction>> getHistory({int page = 1, int perPage = 20}) async {
    final dtos = await _remoteDataSource.getHistory(page: page, perPage: perPage);
    return dtos.map(_toHistory).toList();
  }

  @override
  Future<Loan> borrowBook({
    required String bookId,
    required String idempotencyKey,
  }) async {
    final dto = await _remoteDataSource.borrowBook(
      bookId: bookId,
      idempotencyKey: idempotencyKey,
    );
    return _toLoan(dto);
  }

  @override
  Future<Loan> returnBook({
    required String transactionId,
    required String idempotencyKey,
  }) async {
    final dto = await _remoteDataSource.returnBook(
      transactionId: transactionId,
      idempotencyKey: idempotencyKey,
    );
    return _toLoan(dto);
  }

  @override
  Future<Loan> getTransactionById(String id) async {
    final dto = await _remoteDataSource.getTransactionById(id);
    return _toLoan(dto);
  }

  Loan _toLoan(TransactionDTO dto) {
    return Loan(
      id: dto.id,
      book: dto.bookSnapshot != null ? _toBook(dto.bookSnapshot!) : _emptyBook,
      status: _parseStatus(dto.status),
      dueDate: dto.dueDate != null
          ? DateTime.tryParse(dto.dueDate!) ?? DateTime.now()
          : DateTime.now(),
      borrowDate: dto.borrowDate != null
          ? DateTime.tryParse(dto.borrowDate!)
          : null,
      returnDate: dto.returnDate != null
          ? DateTime.tryParse(dto.returnDate!)
          : null,
      fineAmountCents: dto.fineAmountCents,
      lateDays: dto.lateDays,
    );
  }

  HistoryTransaction _toHistory(TransactionDTO dto) {
    return HistoryTransaction(
      id: dto.id,
      book: dto.bookSnapshot != null ? _toBook(dto.bookSnapshot!) : _emptyBook,
      status: _parseStatus(dto.status),
      borrowDate: dto.borrowDate != null
          ? DateTime.tryParse(dto.borrowDate!)
          : null,
      returnDate: dto.returnDate != null
          ? DateTime.tryParse(dto.returnDate!)
          : null,
      dueDate: dto.dueDate != null
          ? DateTime.tryParse(dto.dueDate!)
          : null,
      fineAmountCents: dto.fineAmountCents,
      lateDays: dto.lateDays,
    );
  }

  Book _toBook(BookDTO dto) {
    return Book(
      id: dto.id,
      title: dto.title,
      author: dto.author,
      category: dto.category,
      isbn: dto.isbn,
      publisher: dto.publisher,
      stock: dto.stock,
      coverUrl: dto.coverUrl,
      synopsis: dto.synopsis,
    );
  }

  TransactionStatus _parseStatus(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return TransactionStatus.pending;
      case 'ACTIVE':
        return TransactionStatus.active;
      case 'RETURN_PENDING':
        return TransactionStatus.returnPending;
      case 'RETURNED':
        return TransactionStatus.returned;
      case 'RETURNED_LATE':
        return TransactionStatus.returnedLate;
      case 'CANCELLED':
        return TransactionStatus.cancelled;
      default:
        return TransactionStatus.pending;
    }
  }

  static const _emptyBook = Book(
    id: '',
    title: '',
    author: '',
    category: '',
    stock: 0,
    synopsis: '',
  );
}
