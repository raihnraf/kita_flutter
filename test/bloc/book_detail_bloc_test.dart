import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/features/books/domain/models/book.dart';
import 'package:kita_flutter/features/books/domain/repositories/book_repository.dart';
import 'package:kita_flutter/features/books/presentation/bloc/book_detail_bloc.dart';
import 'package:mocktail/mocktail.dart';

class MockBookRepository extends Mock implements BookRepository {}

void main() {
  late MockBookRepository bookRepository;

  const testBook = Book(
    id: '1', title: 'Test Book', author: 'Author',
    category: 'Fiksi', stock: 5, synopsis: 'A great book.',
  );

  setUp(() {
    bookRepository = MockBookRepository();
  });

  group('BookDetailBloc', () {
    blocTest<BookDetailBloc, BookDetailState>(
      'emits [Loading, Ready] on successful fetch',
      setUp: () {
        when(() => bookRepository.getBookById('1'))
            .thenAnswer((_) async => testBook);
      },
      build: () => BookDetailBloc(bookRepository: bookRepository),
      act: (bloc) => bloc.add(const BookDetailRequested(bookId: '1')),
      expect: () => [
        isA<BookDetailLoading>(),
        isA<BookDetailReady>(),
      ],
    );

    blocTest<BookDetailBloc, BookDetailState>(
      'emits [Loading, Error] when book not found',
      setUp: () {
        when(() => bookRepository.getBookById('99'))
            .thenAnswer((_) async => null);
      },
      build: () => BookDetailBloc(bookRepository: bookRepository),
      act: (bloc) => bloc.add(const BookDetailRequested(bookId: '99')),
      expect: () => [
        isA<BookDetailLoading>(),
        isA<BookDetailError>().having(
          (s) => s.message, 'message', 'Buku tidak ditemukan',
        ),
      ],
    );

    blocTest<BookDetailBloc, BookDetailState>(
      'emits [Loading, Error] on repository failure',
      setUp: () {
        when(() => bookRepository.getBookById(any()))
            .thenThrow(Exception('Network error'));
      },
      build: () => BookDetailBloc(bookRepository: bookRepository),
      act: (bloc) => bloc.add(const BookDetailRequested(bookId: '1')),
      expect: () => [
        isA<BookDetailLoading>(),
        isA<BookDetailError>(),
      ],
    );
  });
}
