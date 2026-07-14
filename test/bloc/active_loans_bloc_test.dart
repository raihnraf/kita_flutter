import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/transactions/domain/models/transaction.dart';
import 'package:kita_flutter/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:kita_flutter/features/transactions/presentation/bloc/active_loans_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late MockTransactionRepository transactionRepository;

  const testBook = Book(
    id: '1', title: 'Test Book', author: 'Author',
    category: 'Fiksi', stock: 3, synopsis: '',
  );

  final testLoans = [
    Loan(
      id: 'loan-1', book: testBook,
      dueDate: DateTime(2024, 2, 1), status: TransactionStatus.active,
      borrowDate: DateTime(2024, 1, 15),
    ),
    Loan(
      id: 'loan-2', book: testBook,
      dueDate: DateTime(2024, 3, 1), status: TransactionStatus.active,
      borrowDate: DateTime(2024, 2, 15),
    ),
  ];

  setUp(() {
    transactionRepository = MockTransactionRepository();
  });

  group('ActiveLoansBloc', () {
    blocTest<ActiveLoansBloc, ActiveLoansState>(
      'emits [Loading, Ready] on successful load',
      setUp: () {
        when(() => transactionRepository.getActiveLoans())
            .thenAnswer((_) async => testLoans);
      },
      build: () => ActiveLoansBloc(
        transactionRepository: transactionRepository,
      ),
      act: (bloc) => bloc.add(const ActiveLoansRequested()),
      expect: () => [
        isA<ActiveLoansLoading>(),
        isA<ActiveLoansReady>(),
      ],
      verify: (bloc) {
        final state = bloc.state as ActiveLoansReady;
        expect(state.loans.length, 2);
        expect(state.loans[0].status, TransactionStatus.active);
      },
    );

    blocTest<ActiveLoansBloc, ActiveLoansState>(
      'emits [Loading, Error] on failed load',
      setUp: () {
        when(() => transactionRepository.getActiveLoans())
            .thenThrow(Exception('Network error'));
      },
      build: () => ActiveLoansBloc(
        transactionRepository: transactionRepository,
      ),
      act: (bloc) => bloc.add(const ActiveLoansRequested()),
      expect: () => [
        isA<ActiveLoansLoading>(),
        isA<ActiveLoansError>(),
      ],
    );

    blocTest<ActiveLoansBloc, ActiveLoansState>(
      'emits Ready with empty list for no loans',
      setUp: () {
        when(() => transactionRepository.getActiveLoans())
            .thenAnswer((_) async => <Loan>[]);
      },
      build: () => ActiveLoansBloc(
        transactionRepository: transactionRepository,
      ),
      act: (bloc) => bloc.add(const ActiveLoansRequested()),
      expect: () => [
        isA<ActiveLoansLoading>(),
        isA<ActiveLoansReady>(),
      ],
      verify: (bloc) {
        final state = bloc.state as ActiveLoansReady;
        expect(state.loans, isEmpty);
      },
    );
  });
}
