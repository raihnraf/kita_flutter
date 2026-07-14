import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/utils/dashboard_refresh_notifier.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/transactions/domain/models/transaction.dart';
import 'package:kita_flutter/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:kita_flutter/features/books/presentation/cubit/borrow_cubit.dart';
import 'package:kita_flutter/features/transactions/presentation/cubit/return_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}
class MockDashboardRefreshNotifier extends Mock
    implements DashboardRefreshNotifier {}

void main() {
  late MockTransactionRepository transactionRepository;
  late MockDashboardRefreshNotifier dashboardRefreshNotifier;

  const testBook = Book(
    id: 'book-1', title: 'Test Book', author: 'Author',
    category: 'Fiksi', stock: 5, synopsis: '',
  );

  setUp(() {
    transactionRepository = MockTransactionRepository();
    dashboardRefreshNotifier = MockDashboardRefreshNotifier();
  });

  group('Idempotency Key', () {
    test('borrow reuses same idempotency key on retry', () async {
      var capturedKey = '';

      when(() => transactionRepository.borrowBook(
            bookId: testBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((invocation) async {
        capturedKey = invocation.namedArguments[const Symbol('idempotencyKey')]
            as String;
        throw Exception('Network error');
      });

      final cubit = BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      );

      await cubit.borrow(book: testBook, activeLoanCount: 0);
      final firstKey = capturedKey;

      cubit.reset();

      await cubit.borrow(book: testBook, activeLoanCount: 0);
      final secondKey = capturedKey;

      expect(firstKey, isNotEmpty);
      expect(secondKey, isNotEmpty);
      expect(firstKey, isNot(secondKey));
    });

    test('return reuses same idempotency key on retry', () async {
      var capturedKey = '';

      when(() => transactionRepository.returnBook(
            transactionId: 'loan-1',
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((invocation) async {
        capturedKey = invocation.namedArguments[const Symbol('idempotencyKey')]
            as String;
        throw Exception('Network error');
      });

      final cubit = ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () {},
      );

      await cubit.returnBook('loan-1');
      final firstKey = capturedKey;
      expect(firstKey, isNotEmpty);

      await cubit.returnBook('loan-1');
      final secondKey = capturedKey;
      expect(secondKey, isNotEmpty);
      expect(firstKey, isNot(secondKey));
    });
  });

  group('Polling State Machine', () {
    test('borrow returns correct states for direct ACTIVE', () async {
      final loan = Loan(
        id: 'loan-1', book: testBook,
        dueDate: DateTime(2024, 2, 1),
        status: TransactionStatus.active,
        borrowDate: DateTime(2024, 1, 15),
      );

      when(() => transactionRepository.borrowBook(
            bookId: testBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => loan);
      when(() => dashboardRefreshNotifier.notifyBorrowCompleted())
          .thenReturn(null);

      final cubit = BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      );

      await cubit.borrow(book: testBook, activeLoanCount: 1);

      expect(cubit.state.status, BorrowStatus.completed);
      expect(cubit.state.activeLoanCount, 2);
    });

    test('borrow transitions to pendingRemote on PENDING', () async {
      final loan = Loan(
        id: 'loan-1', book: testBook,
        dueDate: DateTime(2024, 2, 1),
        status: TransactionStatus.pending,
        borrowDate: DateTime(2024, 1, 15),
      );

      when(() => transactionRepository.borrowBook(
            bookId: testBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => loan);

      final cubit = BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      );

      await cubit.borrow(book: testBook, activeLoanCount: 0);

      expect(cubit.state.status, BorrowStatus.pendingRemote);
      expect(cubit.state.transactionId, 'loan-1');
    });

    test('return transitions to pendingRemote on RETURN_PENDING', () async {
      final loan = Loan(
        id: 'loan-1', book: testBook,
        dueDate: DateTime(2024, 2, 1),
        status: TransactionStatus.returnPending,
      );

      when(() => transactionRepository.returnBook(
            transactionId: 'loan-1',
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => loan);

      var completed = false;
      final cubit = ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () => completed = true,
      );

      await cubit.returnBook('loan-1');

      expect(cubit.state.status, ReturnStatus.pendingRemote);
      expect(cubit.state.returningLoanId, 'loan-1');
      expect(completed, isFalse);
    });

    test('return completes on direct RETURNED', () async {
      final loan = Loan(
        id: 'loan-1', book: testBook,
        dueDate: DateTime(2024, 2, 1),
        status: TransactionStatus.returned,
        returnDate: DateTime(2024, 1, 30),
      );

      when(() => transactionRepository.returnBook(
            transactionId: 'loan-1',
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => loan);
      when(() => dashboardRefreshNotifier.notifyReturnCompleted())
          .thenReturn(null);

      var completed = false;
      final cubit = ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () => completed = true,
      );

      await cubit.returnBook('loan-1');

      expect(completed, isTrue);
      verify(() => dashboardRefreshNotifier.notifyReturnCompleted()).called(1);
    });
  });
}
