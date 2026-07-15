import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kita_flutter/app/theme/app_theme.dart';
import 'package:kita_flutter/core/utils/dashboard_refresh_notifier.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/books/domain/repositories/book_repository.dart';
import 'package:kita_flutter/features/books/presentation/pages/book_detail_page.dart';
import 'package:kita_flutter/features/transactions/domain/repositories/transaction_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;

class MockBookRepository extends Mock implements BookRepository {}
class MockTransactionRepository extends Mock implements TransactionRepository {}
class MockDashboardRefreshNotifier extends Mock
    implements DashboardRefreshNotifier {}

Widget _detailPage(
  String bookId,
  BookRepository bookRepo,
  TransactionRepository txnRepo,
) {
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<BookRepository>.value(value: bookRepo),
      RepositoryProvider<TransactionRepository>.value(value: txnRepo),
    ],
    child: ChangeNotifierProvider<DashboardRefreshNotifier>.value(
      value: MockDashboardRefreshNotifier(),
      child: MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: GoRouter(
          initialLocation: '/books/$bookId',
          routes: [
            GoRoute(
              path: '/books/:bookId',
              builder: (_, state) => BookDetailPage(
                bookId: state.pathParameters['bookId']!,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  late MockBookRepository bookRepo;
  late MockTransactionRepository txnRepo;

  setUp(() {
    bookRepo = MockBookRepository();
    txnRepo = MockTransactionRepository();
    when(() => txnRepo.getActiveLoans()).thenAnswer((_) async => []);
  });

  testWidgets('shows Pinjam Buku button enabled when available', (tester) async {
    const book = Book(
      id: '1', title: 'Test Book', author: 'Author',
      category: 'Fiksi', stock: 5, synopsis: 'A synopsis.',
    );

    when(() => bookRepo.getBookById('1'))
        .thenAnswer((_) async => book);

    await tester.pumpWidget(_detailPage('1', bookRepo, txnRepo));
    await tester.pumpAndSettle();

    expect(find.text('Pinjam Buku'), findsOneWidget);
    expect(find.text('Sisa 5'), findsOneWidget);
  });

  testWidgets('shows disabled button when stock is 0', (tester) async {
    const book = Book(
      id: '2', title: 'Sold Out', author: 'Author',
      category: 'Fiksi', stock: 0, synopsis: '',
    );

    when(() => bookRepo.getBookById('2'))
        .thenAnswer((_) async => book);

    await tester.pumpWidget(_detailPage('2', bookRepo, txnRepo));
    await tester.pumpAndSettle();

    expect(find.text('Stok buku habis'), findsOneWidget);
  });

  testWidgets('shows error state when book not found', (tester) async {
    when(() => bookRepo.getBookById('99'))
        .thenAnswer((_) async => null);

    await tester.pumpWidget(_detailPage('99', bookRepo, txnRepo));
    await tester.pumpAndSettle();

    expect(find.text('Buku tidak ditemukan'), findsOneWidget);
  });

  testWidgets('shows Sinopsis section', (tester) async {
    const book = Book(
      id: '3', title: 'Story Book', author: 'Writer',
      category: 'Fiksi', stock: 1, synopsis: 'A long synopsis text.',
    );

    when(() => bookRepo.getBookById('3'))
        .thenAnswer((_) async => book);

    await tester.pumpWidget(_detailPage('3', bookRepo, txnRepo));
    await tester.pumpAndSettle();

    expect(find.text('Sinopsis'), findsOneWidget);
    expect(find.text('A long synopsis text.'), findsOneWidget);
  });
}
