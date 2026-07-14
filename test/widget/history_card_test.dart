import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/app/theme/app_theme.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/transactions/domain/models/transaction.dart';
import 'package:kita_flutter/features/transactions/presentation/widgets/history_card.dart';

Widget _wrap(Widget child) {
  return MaterialApp(theme: AppTheme.light(), home: Scaffold(body: child));
}

void main() {
  const testBook = Book(
    id: '1', title: 'Bumi Manusia', author: 'Pramoedya',
    category: 'Fiksi', stock: 3, synopsis: '',
  );

  testWidgets('shows returned status with date range', (tester) async {
    final tx = HistoryTransaction(
      id: 'h-1', book: testBook, status: TransactionStatus.returned,
      borrowDate: DateTime(2024, 1, 1), returnDate: DateTime(2024, 1, 15),
    );

    await tester.pumpWidget(_wrap(HistoryCard(transaction: tx)));
    await tester.pump();

    expect(find.text('Bumi Manusia'), findsOneWidget);
    expect(find.text('RETURNED'), findsOneWidget);
  });

  testWidgets('shows returnedLate with fine amount', (tester) async {
    final tx = HistoryTransaction(
      id: 'h-2', book: testBook, status: TransactionStatus.returnedLate,
      borrowDate: DateTime(2024, 1, 1), returnDate: DateTime(2024, 1, 20),
      lateDays: 5, fineAmountCents: 500000,
    );

    await tester.pumpWidget(_wrap(HistoryCard(transaction: tx)));

    expect(find.text('RETURNED_LATE'), findsOneWidget);
    expect(find.textContaining('Rp'), findsOneWidget);
  });

  testWidgets('shows cancelled with strikethrough', (tester) async {
    const tx = HistoryTransaction(
      id: 'h-3', book: testBook, status: TransactionStatus.cancelled,
    );

    await tester.pumpWidget(_wrap(const HistoryCard(transaction: tx)));
    await tester.pump();

    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('Bumi Manusia'), findsOneWidget);
  });

  testWidgets('shows pending with waiting message', (tester) async {
    const tx = HistoryTransaction(
      id: 'h-4', book: testBook, status: TransactionStatus.pending,
    );

    await tester.pumpWidget(_wrap(const HistoryCard(transaction: tx)));
    await tester.pump();

    expect(find.text('PENDING'), findsOneWidget);
    expect(find.text('Menunggu persetujuan admin'), findsOneWidget);
  });
}
