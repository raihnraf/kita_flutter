import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/utils/dashboard_refresh_notifier.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/books/presentation/cubit/borrow_cubit.dart';
import 'package:kita_flutter/features/transactions/domain/models/transaction.dart';
import 'package:kita_flutter/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}
class MockDashboardRefreshNotifier extends Mock
    implements DashboardRefreshNotifier {}

void main() {
  late MockTransactionRepository transactionRepository;
  late MockDashboardRefreshNotifier dashboardRefreshNotifier;

  const testBook = Book(
    id: 'book-1',
    title: 'Test Book',
    author: 'Author',
    category: 'Fiksi',
    stock: 5,
    synopsis: '',
  );

  final testLoan = Loan(
    id: 'loan-1',
    book: testBook,
    dueDate: DateTime(2024, 2, 1),
    status: TransactionStatus.active,
    borrowDate: DateTime(2024, 1, 15),
  );

  final pendingLoan = Loan(
    id: 'loan-1',
    book: testBook,
    dueDate: DateTime(2024, 2, 1),
    status: TransactionStatus.pending,
    borrowDate: DateTime(2024, 1, 15),
  );

  setUp(() {
    transactionRepository = MockTransactionRepository();
    dashboardRefreshNotifier = MockDashboardRefreshNotifier();
  });

  group('BorrowCubit', () {
    blocTest<BorrowCubit, BorrowState>(
      'emits submitting then completed on direct ACTIVE response',
      setUp: () {
        when(() => transactionRepository.borrowBook(
              bookId: testBook.id,
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenAnswer((_) async => testLoan);
        when(() => dashboardRefreshNotifier.notifyBorrowCompleted())
            .thenReturn(null);
      },
      build: () => BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      ),
      seed: () => const BorrowIdle(activeLoanCount: 1, activeLoanCountLoaded: true),
      act: (cubit) => cubit.borrow(book: testBook),
      expect: () => [
        isA<BorrowSubmitting>().having(
          (s) => s.activeLoanCount, 'activeLoanCount', 1,
        ),
        isA<BorrowCompleted>().having(
          (s) => s.activeLoanCount, 'activeLoanCount', 2,
        ),
      ],
      verify: (_) {
        verify(() => dashboardRefreshNotifier.notifyBorrowCompleted())
            .called(1);
      },
    );

    blocTest<BorrowCubit, BorrowState>(
      'emits submitting then pending on PENDING response',
      setUp: () {
        when(() => transactionRepository.borrowBook(
              bookId: testBook.id,
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenAnswer((_) async => pendingLoan);
      },
      build: () => BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      ),
      seed: () => const BorrowIdle(activeLoanCount: 0, activeLoanCountLoaded: true),
      act: (cubit) => cubit.borrow(book: testBook),
      expect: () => [
        isA<BorrowSubmitting>(),
        isA<BorrowPending>().having(
          (s) => s.transactionId, 'transactionId', 'loan-1',
        ),
      ],
    );

    blocTest<BorrowCubit, BorrowState>(
      'emits failed on repository error',
      setUp: () {
        when(() => transactionRepository.borrowBook(
              bookId: any(named: 'bookId'),
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenThrow(Exception('Server error'));
      },
      build: () => BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      ),
      seed: () => const BorrowIdle(activeLoanCount: 0, activeLoanCountLoaded: true),
      act: (cubit) => cubit.borrow(book: testBook),
      expect: () => [
        isA<BorrowSubmitting>(),
        isA<BorrowFailed>().having(
          (s) => s.errorMessage, 'errorMessage', 'Terjadi kesalahan yang tidak diketahui',
        ),
      ],
    );

    blocTest<BorrowCubit, BorrowState>(
      'ignores borrow when already processing',
      setUp: () {
        when(() => transactionRepository.borrowBook(
              bookId: any(named: 'bookId'),
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenAnswer((_) async { throw Exception('Should not be called'); });
      },
      build: () => BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      ),
      seed: () => const BorrowSubmitting(activeLoanCount: 0, idempotencyKey: 'key-1'),
      act: (cubit) => cubit.borrow(book: testBook),
      expect: () => [],
    );

    blocTest<BorrowCubit, BorrowState>(
      'emits failed when activeLoanCount reaches max',
      build: () => BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      ),
      seed: () => const BorrowIdle(activeLoanCount: 3, activeLoanCountLoaded: true),
      act: (cubit) => cubit.borrow(book: testBook),
      expect: () => [
        isA<BorrowFailed>().having(
          (s) => s.errorMessage, 'errorMessage', 'Sudah mencapai maksimal 3 buku',
        ),
      ],
      verify: (_) {
        verifyNever(() => transactionRepository.borrowBook(
              bookId: any(named: 'bookId'),
              idempotencyKey: any(named: 'idempotencyKey'),
            ));
      },
    );

    blocTest<BorrowCubit, BorrowState>(
      'keeps max-loan enforcement on retry after failed quota state',
      build: () => BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      ),
      seed: () => const BorrowFailed(
        errorMessage: 'Sudah mencapai maksimal 3 buku',
        idempotencyKey: '',
        activeLoanCount: 3,
      ),
      act: (cubit) => cubit.borrow(book: testBook),
      expect: () => [
        isA<BorrowFailed>()
            .having(
              (s) => s.errorMessage,
              'errorMessage',
              'Sudah mencapai maksimal 3 buku',
            )
            .having(
              (s) => s.activeLoanCount,
              'activeLoanCount',
              3,
            ),
      ],
      verify: (_) {
        verifyNever(() => transactionRepository.borrowBook(
              bookId: any(named: 'bookId'),
              idempotencyKey: any(named: 'idempotencyKey'),
            ));
      },
    );

    blocTest<BorrowCubit, BorrowState>(
      'emits failed when book is out of stock',
      build: () => BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      ),
      seed: () => const BorrowIdle(activeLoanCount: 0, activeLoanCountLoaded: true),
      act: (cubit) => cubit.borrow(
        book: const Book(
          id: 'book-empty',
          title: 'Empty Book',
          author: 'Author',
          category: 'Fiksi',
          stock: 0,
          synopsis: '',
        ),
      ),
      expect: () => [
        isA<BorrowFailed>().having(
          (s) => s.errorMessage, 'errorMessage', 'Stok buku habis',
        ),
      ],
      verify: (_) {
        verifyNever(() => transactionRepository.borrowBook(
              bookId: any(named: 'bookId'),
              idempotencyKey: any(named: 'idempotencyKey'),
            ));
      },
    );
  });
}
