import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/books/domain/repositories/book_repository.dart';
import 'package:kita_flutter/features/books/presentation/bloc/catalog_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockBookRepository extends Mock implements BookRepository {}

void main() {
  late MockBookRepository bookRepository;

  setUp(() {
    bookRepository = MockBookRepository();
  });

  Book testBook(
    String id,
    String title, {
    int stock = 1,
    String category = 'Fiksi',
  }) =>
      Book(
        id: id,
        title: title,
        author: 'Author',
        category: category,
        stock: stock,
        synopsis: '',
      );

  group('CatalogBloc', () {
    blocTest<CatalogBloc, CatalogState>(
      'emits [Loading, Ready] on successful load',
      setUp: () {
        when(() => bookRepository.getBooks(
              query: any(named: 'query'),
              category: any(named: 'category'),
            )).thenAnswer((_) async => (
                books: <Book>[
                  testBook('1', 'Book One'),
                  testBook('2', 'Book Two')
                ],
                total: 2,
              ));
      },
      build: () => CatalogBloc(bookRepository: bookRepository),
      act: (bloc) => bloc.add(const CatalogLoaded()),
      expect: () => [
        isA<CatalogLoading>(),
        isA<CatalogReady>(),
      ],
      verify: (bloc) {
        final state = bloc.state as CatalogReady;
        expect(state.books.length, 2);
        expect(state.total, 2);
      },
    );

    blocTest<CatalogBloc, CatalogState>(
      'emits [Loading, Error] on failed load',
      setUp: () {
        when(() => bookRepository.getBooks(
              query: any(named: 'query'),
              category: any(named: 'category'),
            )).thenThrow(Exception('Network error'));
      },
      build: () => CatalogBloc(bookRepository: bookRepository),
      act: (bloc) => bloc.add(const CatalogLoaded(
            query: 'search',
            category: 'Fiksi',
          )),
      expect: () => [
        isA<CatalogLoading>(),
        isA<CatalogError>(),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'emits Ready with empty list when no results',
      setUp: () {
        when(() => bookRepository.getBooks(
              query: any(named: 'query'),
              category: any(named: 'category'),
            )).thenAnswer((_) async => (books: <Book>[], total: 0));
      },
      build: () => CatalogBloc(bookRepository: bookRepository),
      act: (bloc) => bloc.add(const CatalogLoaded()),
      expect: () => [
        isA<CatalogLoading>(),
        isA<CatalogReady>(),
      ],
      verify: (bloc) {
        final state = bloc.state as CatalogReady;
        expect(state.books, isEmpty);
        expect(state.total, 0);
      },
    );

    blocTest<CatalogBloc, CatalogState>(
      'preserves categories and sort mode when loading a filtered category',
      setUp: () {
        when(() => bookRepository.getBooks(
              query: any(named: 'query'),
              category: any(named: 'category'),
            )).thenAnswer((invocation) async {
          final categoryArg =
              invocation.namedArguments[const Symbol('category')] as String?;
          if (categoryArg == 'Fiksi') {
            return (
              books: [testBook('1', 'Book One', category: 'Fiksi')],
              total: 1,
            );
          }
          return (
            books: [
              testBook('1', 'Book One', category: 'Fiksi'),
              testBook('2', 'Book Two', category: 'Sains'),
            ],
            total: 2,
          );
        });
      },
      build: () => CatalogBloc(bookRepository: bookRepository),
      act: (bloc) async {
        bloc.add(const CatalogLoaded());
        await bloc.stream.firstWhere((state) => state is CatalogReady);
        bloc.add(const CatalogLoaded(category: 'Fiksi'));
      },
      expect: () => [
        isA<CatalogLoading>(),
        isA<CatalogReady>(),
        isA<CatalogLoading>().having(
          (s) => s.categories,
          'categories',
          ['Fiksi', 'Sains'],
        ),
        isA<CatalogReady>().having(
          (s) => s.categories,
          'categories',
          ['Fiksi', 'Sains'],
        ),
      ],
    );

    blocTest<CatalogBloc, CatalogState>(
      'emits loadMoreRunning then appends books on CatalogNextPageRequested',
      setUp: () {
        when(() => bookRepository.getBooks(
              query: any(named: 'query'),
              category: any(named: 'category'),
              page: 2,
            )).thenAnswer((_) async => (
                books: <Book>[testBook('3', 'Book Three')],
                total: 3,
              ));
      },
      build: () => CatalogBloc(bookRepository: bookRepository),
      seed: () => CatalogReady(
        books: [testBook('1', 'Book One'), testBook('2', 'Book Two')],
        total: 3,
        page: 1,
        hasReachedMax: false,
      ),
      act: (bloc) => bloc.add(const CatalogNextPageRequested()),
      expect: () => [
        isA<CatalogReady>().having((s) => s.isLoadMoreRunning, 'isLoadMoreRunning', true),
        isA<CatalogReady>()
            .having((s) => s.books.length, 'books length', 3)
            .having((s) => s.page, 'page', 2)
            .having((s) => s.hasReachedMax, 'hasReachedMax', true)
            .having((s) => s.isLoadMoreRunning, 'isLoadMoreRunning', false),
      ],
    );
  });
}
