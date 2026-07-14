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
      'emits completed on direct ACTIVE response',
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
      act: (cubit) => cubit.borrow(book: testBook, activeLoanCount: 1),
      expect: () => [
        isA<BorrowState>().having(
          (s) => s.status,
          'status',
          BorrowStatus.submitting,
        ),
        isA<BorrowState>().having(
          (s) => s.status,
          'status',
          BorrowStatus.completed,
        ),
      ],
      verify: (_) {
        verify(() => dashboardRefreshNotifier.notifyBorrowCompleted())
            .called(1);
      },
    );

    blocTest<BorrowCubit, BorrowState>(
      'emits submitting then pendingRemote on PENDING response',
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
      act: (cubit) => cubit.borrow(book: testBook, activeLoanCount: 0),
      expect: () => [
        isA<BorrowState>().having(
          (s) => s.status, 'status', BorrowStatus.submitting,
        ),
        isA<BorrowState>().having(
          (s) => s.status, 'status', BorrowStatus.pendingRemote,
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
      act: (cubit) => cubit.borrow(book: testBook, activeLoanCount: 0),
      expect: () => [
        isA<BorrowState>().having(
          (s) => s.status, 'status', BorrowStatus.submitting,
        ),
        isA<BorrowState>().having(
          (s) => s.status, 'status', BorrowStatus.failed,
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
      seed: () => const BorrowState(status: BorrowStatus.submitting),
      act: (cubit) => cubit.borrow(book: testBook, activeLoanCount: 0),
      expect: () => [],
    );
  });
}
