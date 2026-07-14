import '../../../books/domain/models/book.dart';
import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

class TransactionRepositoryFixture implements TransactionRepository {
  @override
  Future<List<Loan>> getActiveLoans() async => _loans;

  @override
  Future<List<HistoryTransaction>> getHistory() async => _history;

  @override
  Future<Loan> borrowBook({
    required String bookId,
    required String idempotencyKey,
  }) async {
    return Loan(
      id: 'loan-new-${bookId.hashCode}',
      book: _source.firstWhere((b) => b.id == bookId, orElse: () => _source.first),
      dueDate: DateTime.now().add(const Duration(days: 14)),
      status: TransactionStatus.pending,
      borrowDate: DateTime.now(),
    );
  }

  @override
  Future<Loan> returnBook({
    required String transactionId,
    required String idempotencyKey,
  }) async {
    final existing = _loans.firstWhere(
      (l) => l.id == transactionId,
      orElse: () => _loans.first,
    );
    return Loan(
      id: existing.id,
      book: existing.book,
      dueDate: existing.dueDate,
      status: TransactionStatus.returnPending,
      borrowDate: existing.borrowDate,
    );
  }

  @override
  Future<Loan> getTransactionById(String id) async {
    final loan = _loans.cast<Loan?>().firstWhere(
      (l) => l?.id == id,
      orElse: () => null,
    );
    if (loan != null) return loan;
    return Loan(
      id: id,
      book: _source.first,
      dueDate: DateTime.now(),
      status: TransactionStatus.pending,
    );
  }
}

const _bookFilosofiTeras = Book(
  id: 'book-4',
  title: 'Filosofi Teras',
  author: 'Henry Manampiring',
  category: 'Filsafat',
  stock: 2,
  synopsis: '',
);

const _bookDune = Book(
  id: 'book-5',
  title: 'Dune',
  author: 'Frank Herbert',
  category: 'Fiksi Ilmiah',
  stock: 3,
  synopsis: '',
);

const _bookHujanBulanJuni = Book(
  id: 'book-6',
  title: 'Hujan Bulan Juni',
  author: 'Sapardi Djoko Damono',
  category: 'Puisi',
  stock: 4,
  synopsis: '',
);

const _bookSapiens = Book(
  id: 'book-3',
  title: 'Sapiens: Riwayat Singkat Umat Manusia',
  author: 'Yuval Noah Harari',
  category: 'Sains & Sejarah',
  stock: 1,
  synopsis: '',
);

const _bookGlassCities = Book(
  id: 'book-7',
  title: 'The Glass Cities',
  author: 'Paul Auster',
  category: 'Fiksi',
  stock: 2,
  synopsis: '',
);

const _bookHarryPotter = Book(
  id: 'book-2',
  title: 'Harry Potter dan Batu Bertuah',
  author: 'J.K. Rowling',
  category: 'Fantasi',
  stock: 0,
  synopsis: '',
);

const _bookBumiManusia = Book(
  id: 'book-1',
  title: 'Bumi Manusia',
  author: 'Pramoedya Ananta Toer',
  category: 'Fiksi Sejarah',
  isbn: '9789799731235',
  publisher: 'Lentera Dipantara',
  stock: 5,
  synopsis: '',
);

const _source = [
  _bookBumiManusia,
  _bookHarryPotter,
  _bookSapiens,
  _bookFilosofiTeras,
  _bookDune,
  _bookHujanBulanJuni,
  _bookGlassCities,
];

final _loans = [
  Loan(
    id: 'loan-1',
    book: _bookFilosofiTeras,
    dueDate: DateTime.now().add(const Duration(days: 14)),
    status: TransactionStatus.active,
    borrowDate: DateTime.now().subtract(const Duration(days: 7)),
  ),
  Loan(
    id: 'loan-2',
    book: _bookDune,
    dueDate: DateTime.now().add(const Duration(days: 10)),
    status: TransactionStatus.returnPending,
    borrowDate: DateTime.now().subtract(const Duration(days: 3)),
  ),
  Loan(
    id: 'loan-3',
    book: _bookHujanBulanJuni,
    dueDate: DateTime.now().add(const Duration(days: 21)),
    status: TransactionStatus.active,
    borrowDate: DateTime.now(),
  ),
];

final _history = [
  HistoryTransaction(
    id: 'hist-1',
    book: _bookSapiens,
    status: TransactionStatus.returned,
    borrowDate: DateTime.now().subtract(const Duration(days: 30)),
    returnDate: DateTime.now().subtract(const Duration(days: 16)),
  ),
  HistoryTransaction(
    id: 'hist-2',
    book: _bookGlassCities,
    status: TransactionStatus.returnedLate,
    borrowDate: DateTime.now().subtract(const Duration(days: 45)),
    returnDate: DateTime.now().subtract(const Duration(days: 30)),
    lateDays: 2,
    fineAmountCents: 500000,
  ),
  const HistoryTransaction(
    id: 'hist-3',
    book: _bookHarryPotter,
    status: TransactionStatus.cancelled,
  ),
  const HistoryTransaction(
    id: 'hist-4',
    book: _bookBumiManusia,
    status: TransactionStatus.pending,
  ),
];
