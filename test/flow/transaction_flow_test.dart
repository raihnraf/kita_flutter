import 'dart:async';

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

  group('Borrow Flow', () {
    test('borrow allowed regardless of stock count (UI enforces limit)', () async {
      const outOfStockBook = Book(
        id: 'book-2', title: 'Sold Out', author: 'Author',
        category: 'Fiksi', stock: 0, synopsis: '',
      );

      final loan = Loan(
        id: 'loan-1', book: outOfStockBook,
        dueDate: DateTime(2024, 2, 1),
        status: TransactionStatus.active,
      );

      when(() => transactionRepository.borrowBook(
            bookId: outOfStockBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async => loan);
      when(() => dashboardRefreshNotifier.notifyBorrowCompleted())
          .thenReturn(null);

      final cubit = BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      );

      await cubit.borrow(book: outOfStockBook, activeLoanCount: 0);

      expect(cubit.state.status, BorrowStatus.completed);
      verify(() => transactionRepository.borrowBook(
            bookId: outOfStockBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).called(1);
    });

    test('borrow processes even with 3 active loans (UI enforces limit)', () async {
      final loan = Loan(
        id: 'loan-1', book: testBook,
        dueDate: DateTime(2024, 2, 1),
        status: TransactionStatus.active,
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

      await cubit.borrow(book: testBook, activeLoanCount: 3);

      expect(cubit.state.status, BorrowStatus.completed);
      expect(cubit.state.activeLoanCount, 4);
      verify(() => transactionRepository.borrowBook(
            bookId: testBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).called(1);
    });

    test('borrow blocked during submitting state', () async {
      when(() => transactionRepository.borrowBook(
            bookId: testBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return Loan(
          id: 'loan-1', book: testBook,
          dueDate: DateTime(2024, 2, 1),
          status: TransactionStatus.active,
        );
      });

      final cubit = BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      );

      // Fire borrow without awaiting to trigger submitting state
      unawaited(cubit.borrow(book: testBook, activeLoanCount: 0));
      await Future.delayed(Duration.zero);

      expect(cubit.state.status, BorrowStatus.submitting);

      await cubit.borrow(book: testBook, activeLoanCount: 0);

      expect(cubit.state.status, BorrowStatus.submitting);
      verify(() => transactionRepository.borrowBook(
            bookId: testBook.id,
            idempotencyKey: any(named: 'idempotencyKey'),
          )).called(1);
    });
  });

  group('Return Flow', () {
    test('return blocked during submitting state', () async {
      when(() => transactionRepository.returnBook(
            transactionId: 'loan-1',
            idempotencyKey: any(named: 'idempotencyKey'),
          )).thenAnswer((_) async {
        await Future.delayed(const Duration(milliseconds: 100));
        return Loan(
          id: 'loan-1', book: testBook,
          dueDate: DateTime(2024, 2, 1),
          status: TransactionStatus.returned,
        );
      });

      final cubit = ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () {},
      );

      unawaited(cubit.returnBook('loan-1'));
      await Future.delayed(Duration.zero);

      expect(cubit.state.status, ReturnStatus.submitting);

      await cubit.returnBook('loan-1');

      expect(cubit.state.status, ReturnStatus.submitting);
      verify(() => transactionRepository.returnBook(
            transactionId: 'loan-1',
            idempotencyKey: any(named: 'idempotencyKey'),
          )).called(1);
    });

    test('cross-screen refresh triggered on borrow completion', () async {
      when(() => dashboardRefreshNotifier.notifyBorrowCompleted())
          .thenReturn(null);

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

      final cubit = BorrowCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
      );

      await cubit.borrow(book: testBook, activeLoanCount: 1);

      verify(() => dashboardRefreshNotifier.notifyBorrowCompleted()).called(1);
    });

    test('cross-screen refresh triggered on return completion', () async {
      when(() => dashboardRefreshNotifier.notifyReturnCompleted())
          .thenReturn(null);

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

      var completed = false;
      final cubit = ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () => completed = true,
      );

      await cubit.returnBook('loan-1');

      verify(() => dashboardRefreshNotifier.notifyReturnCompleted()).called(1);
      expect(completed, isTrue);
    });
  });
}
