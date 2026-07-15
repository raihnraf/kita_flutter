import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';

part 'book_detail_event.dart';
part 'book_detail_state.dart';

class BookDetailBloc extends Bloc<BookDetailEvent, BookDetailState> {
  BookDetailBloc({
    required BookRepository bookRepository,
  })  : _bookRepository = bookRepository,
        super(const BookDetailInitial()) {
    on<BookDetailRequested>(_onRequested);
  }

  final BookRepository _bookRepository;

  void refresh() {
    final s = state;
    if (s is BookDetailReady) {
      add(BookDetailRequested(bookId: s.book.id));
    }
  }

  Future<void> _onRequested(
    BookDetailRequested event,
    Emitter<BookDetailState> emit,
  ) async {
    emit(const BookDetailLoading());
    try {
      final book = await _bookRepository.getBookById(event.bookId);
      if (book != null) {
        emit(BookDetailReady(book: book));
      } else {
        emit(const BookDetailError(message: 'Buku tidak ditemukan'));
      }
    } on AppException catch (e) {
      emit(BookDetailError(message: e.message));
    } catch (e) {
      emit(const BookDetailError(message: 'Terjadi kesalahan yang tidak diketahui'));
    }
  }
}
