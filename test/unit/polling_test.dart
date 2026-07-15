import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/utils/dashboard_refresh_notifier.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/books/presentation/cubit/borrow_cubit.dart';
import 'package:kita_flutter/features/transactions/domain/models/transaction.dart';
import 'package:kita_flutter/features/transactions/domain/repositories/transaction_repository.dart';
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
      var callCount = 0;
      String? capturedKey;

      when(() => transactionRepository.borrowBook(
            bookId: testBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((invocation) async {
        capturedKey = invocation.namedArguments[const Symbol('idempotencyKey')]
            as String;
        callCount++;
        throw Exception('Network error');
      });

      final cubit = BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      );

      await cubit.borrow(book: testBook);
      final firstKey = capturedKey;
      expect(firstKey, isNotEmpty);
      expect(callCount, 1);

      await cubit.borrow(book: testBook);
      final secondKey = capturedKey;
      expect(secondKey, isNotEmpty);
      expect(secondKey, equals(firstKey));
      expect(callCount, 2);
    });

    test('return reuses same idempotency key on retry', () async {
      var callCount = 0;
      String? capturedKey;

      when(() => transactionRepository.returnBook(
            transactionId: 'loan-1',
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((invocation) async {
        capturedKey = invocation.namedArguments[const Symbol('idempotencyKey')]
            as String;
        callCount++;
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
      expect(callCount, 1);

      await cubit.returnBook('loan-1');
      final secondKey = capturedKey;
      expect(secondKey, isNotEmpty);
      expect(secondKey, equals(firstKey));
      expect(callCount, 2);
    });
  });

  group('State Machine', () {
    test('borrow emits completed for direct ACTIVE', () async {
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
      cubit.emit(const BorrowIdle(activeLoanCount: 1, activeLoanCountLoaded: true));

      await cubit.borrow(book: testBook);

      expect(cubit.state, isA<BorrowCompleted>());
      expect((cubit.state as BorrowCompleted).activeLoanCount, 2);
    });

    test('borrow emits pending for PENDING', () async {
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

      await cubit.borrow(book: testBook);

      expect(cubit.state, isA<BorrowPending>());
      expect((cubit.state as BorrowPending).transactionId, 'loan-1');
    });

    test('return emits pending for RETURN_PENDING', () async {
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

      expect(cubit.state, isA<ReturnPending>());
      expect((cubit.state as ReturnPending).loanId, 'loan-1');
      expect(completed, isFalse);
    });

    test('return emits completed on direct RETURNED', () async {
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
