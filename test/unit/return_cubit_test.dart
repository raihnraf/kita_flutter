import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/core/utils/dashboard_refresh_notifier.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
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
  bool completed = false;

  const testBook = Book(
    id: 'book-1',
    title: 'Test Book',
    author: 'Author',
    category: 'Fiksi',
    stock: 5,
    synopsis: '',
  );

  final returnPendingLoan = Loan(
    id: 'loan-1',
    book: testBook,
    dueDate: DateTime(2024, 2, 1),
    status: TransactionStatus.returnPending,
  );

  final returnedLoan = Loan(
    id: 'loan-1',
    book: testBook,
    dueDate: DateTime(2024, 2, 1),
    status: TransactionStatus.returned,
    returnDate: DateTime(2024, 1, 30),
  );

  setUp(() {
    transactionRepository = MockTransactionRepository();
    dashboardRefreshNotifier = MockDashboardRefreshNotifier();
    completed = false;
  });

  group('ReturnCubit', () {
    blocTest<ReturnCubit, ReturnState>(
      'completes on direct RETURNED response',
      setUp: () {
        when(() => transactionRepository.returnBook(
              transactionId: 'loan-1',
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenAnswer((_) async => returnedLoan);
        when(() => dashboardRefreshNotifier.notifyReturnCompleted())
            .thenReturn(null);
      },
      build: () => ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () => completed = true,
      ),
      act: (cubit) => cubit.returnBook('loan-1'),
      expect: () => [
        isA<ReturnState>().having(
          (s) => s.status, 'status', ReturnStatus.submitting,
        ),
      ],
      verify: (_) {
        expect(completed, isTrue);
        verify(() => dashboardRefreshNotifier.notifyReturnCompleted())
            .called(1);
      },
    );

    blocTest<ReturnCubit, ReturnState>(
      'emits submitting then pendingRemote on RETURN_PENDING response',
      setUp: () {
        when(() => transactionRepository.returnBook(
              transactionId: 'loan-1',
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenAnswer((_) async => returnPendingLoan);
      },
      build: () => ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () => completed = true,
      ),
      act: (cubit) => cubit.returnBook('loan-1'),
      expect: () => [
        isA<ReturnState>().having(
          (s) => s.status, 'status', ReturnStatus.submitting,
        ),
        isA<ReturnState>().having(
          (s) => s.status, 'status', ReturnStatus.pendingRemote,
        ),
      ],
    );

    blocTest<ReturnCubit, ReturnState>(
      'emits failed on repository error',
      setUp: () {
        when(() => transactionRepository.returnBook(
              transactionId: any(named: 'transactionId'),
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenThrow(Exception('Server error'));
      },
      build: () => ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () => completed = true,
      ),
      act: (cubit) => cubit.returnBook('loan-1'),
      expect: () => [
        isA<ReturnState>().having(
          (s) => s.status, 'status', ReturnStatus.submitting,
        ),
        isA<ReturnState>().having(
          (s) => s.status, 'status', ReturnStatus.failed,
        ),
      ],
      verify: (_) {
        expect(completed, isFalse);
      },
    );

    blocTest<ReturnCubit, ReturnState>(
      'emits pendingRemote then failed on ACTIVE fallback from poll',
      setUp: () {
        when(() => transactionRepository.returnBook(
              transactionId: 'loan-1',
              idempotencyKey: any(named: 'idempotencyKey'),
            )).thenAnswer((_) async => returnPendingLoan);
      },
      build: () => ReturnCubit(
        transactionRepository: transactionRepository,
        dashboardRefreshNotifier: dashboardRefreshNotifier,
        onCompleted: () => completed = true,
      ),
      act: (cubit) => cubit.returnBook('loan-1'),
      expect: () => [
        isA<ReturnState>().having(
          (s) => s.status, 'status', ReturnStatus.submitting,
        ),
        isA<ReturnState>().having(
          (s) => s.status, 'status', ReturnStatus.pendingRemote,
        ),
      ],
    );
  });
}
