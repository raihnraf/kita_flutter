import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kita_flutter/app/theme/app_theme.dart';
import 'package:kita_flutter/core/utils/dashboard_refresh_notifier.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/books/domain/repositories/book_repository.dart';
import 'package:kita_flutter/features/books/presentation/pages/catalog_page.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart' show ChangeNotifierProvider;

class MockBookRepository extends Mock implements BookRepository {}
class MockDashboardRefreshNotifier extends Mock
    implements DashboardRefreshNotifier {}

Widget _buildTestApp(Widget child) {
  return MaterialApp.router(
    theme: AppTheme.light(),
    routerConfig: GoRouter(
      initialLocation: '/catalog',
      routes: [GoRoute(path: '/catalog', builder: (_, __) => child)],
    ),
  );
}

Widget _catalogWithRepo(BookRepository repo) {
  return MultiRepositoryProvider(
    providers: [
      RepositoryProvider<BookRepository>.value(value: repo),
    ],
    child: ChangeNotifierProvider<DashboardRefreshNotifier>.value(
      value: MockDashboardRefreshNotifier(),
      child: _buildTestApp(const CatalogPage()),
    ),
  );
}

void main() {
  late MockBookRepository repo;

  setUp(() {
    repo = MockBookRepository();
  });

  testWidgets('shows loading indicator initially', (tester) async {
    final completer = Completer<({List<Book> books, int total})>();
    when(() => repo.getBooks(
          query: any(named: 'query'),
          category: any(named: 'category'),
        )).thenAnswer((_) => completer.future);

    await tester.pumpWidget(_catalogWithRepo(repo));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete((books: <Book>[], total: 0));
    await tester.pumpAndSettle();
  });

  testWidgets('shows book cards when data loaded', (tester) async {
    final books = [
      const Book(
        id: '1', title: 'Bumi Manusia', author: 'Pramoedya',
        category: 'Fiksi', stock: 5, synopsis: '',
      ),
      const Book(
        id: '2', title: 'Dune', author: 'Frank Herbert',
        category: 'Fiksi', stock: 3, synopsis: '',
      ),
    ];

    when(() => repo.getBooks(
          query: any(named: 'query'),
          category: any(named: 'category'),
        )).thenAnswer((_) async => (books: books, total: 2));

    await tester.pumpWidget(_catalogWithRepo(repo));
    await tester.pumpAndSettle();

    expect(find.text('Bumi Manusia'), findsOneWidget);
    expect(find.text('Dune'), findsOneWidget);
    expect(find.text('Menampilkan 2 dari 2 buku'), findsOneWidget);
  });

  testWidgets('shows empty state when no books', (tester) async {
    when(() => repo.getBooks(
          query: any(named: 'query'),
          category: any(named: 'category'),
        )).thenAnswer((_) async => (books: <Book>[], total: 0));

    await tester.pumpWidget(_catalogWithRepo(repo));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada buku ditemukan'), findsOneWidget);
  });

  testWidgets('shows error state with retry button', (tester) async {
    when(() => repo.getBooks(
          query: any(named: 'query'),
          category: any(named: 'category'),
        )).thenThrow(Exception('Network error'));

    await tester.pumpWidget(_catalogWithRepo(repo));
    await tester.pumpAndSettle();

    expect(find.text('Gagal memuat katalog'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);
  });

  testWidgets('category chips filter books', (tester) async {
    final books = [
      const Book(
        id: '1', title: 'Bumi Manusia', author: 'Pramoedya',
        category: 'Fiksi', stock: 5, synopsis: '',
      ),
      const Book(
        id: '2', title: 'Kosmologi', author: 'Stephen Hawking',
        category: 'Sains', stock: 3, synopsis: '',
      ),
    ];

    when(() => repo.getBooks(
          query: any(named: 'query'),
          category: any(named: 'category'),
        )).thenAnswer((_) async => (books: books, total: 2));

    await tester.pumpWidget(_catalogWithRepo(repo));
    await tester.pumpAndSettle();

    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Fiksi'), findsAtLeastNWidgets(1));
    expect(find.text('Sains'), findsAtLeastNWidgets(1));
    expect(find.text('Sejarah'), findsNothing);
    expect(find.text('Biografi'), findsNothing);

    await tester.tap(find.text('Fiksi').first);
    await tester.pumpAndSettle();

    verify(() => repo.getBooks(
          query: any(named: 'query'),
          category: 'Fiksi',
        )).called(1);
  });
}
