import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/transactions/domain/models/transaction.dart';
import 'package:kita_flutter/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:kita_flutter/features/transactions/presentation/bloc/history_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockTransactionRepository extends Mock implements TransactionRepository {}

void main() {
  late MockTransactionRepository transactionRepository;

  const testBook = Book(
    id: '1', title: 'Test Book', author: 'Author',
    category: 'Fiksi', stock: 3, synopsis: '',
  );

  final testTransactions = [
    const HistoryTransaction(
      id: 'h-1', book: testBook, status: TransactionStatus.returned,
    ),
    const HistoryTransaction(
      id: 'h-2', book: testBook, status: TransactionStatus.cancelled,
    ),
  ];

  setUp(() {
    transactionRepository = MockTransactionRepository();
  });

  group('HistoryBloc', () {
    blocTest<HistoryBloc, HistoryState>(
      'emits [Loading, Ready] on successful load',
      setUp: () {
        when(() => transactionRepository.getHistory())
            .thenAnswer((_) async => testTransactions);
      },
      build: () => HistoryBloc(
        transactionRepository: transactionRepository,
      ),
      act: (bloc) => bloc.add(const HistoryRequested()),
      expect: () => [
        isA<HistoryLoading>(),
        isA<HistoryReady>(),
      ],
      verify: (bloc) {
        final state = bloc.state as HistoryReady;
        expect(state.transactions.length, 2);
        expect(state.transactions[0].status, TransactionStatus.returned);
        expect(state.transactions[1].status, TransactionStatus.cancelled);
      },
    );

    blocTest<HistoryBloc, HistoryState>(
      'emits [Loading, Error] on failed load',
      setUp: () {
        when(() => transactionRepository.getHistory())
            .thenThrow(Exception('Network error'));
      },
      build: () => HistoryBloc(
        transactionRepository: transactionRepository,
      ),
      act: (bloc) => bloc.add(const HistoryRequested()),
      expect: () => [
        isA<HistoryLoading>(),
        isA<HistoryError>(),
      ],
    );
  });
}
