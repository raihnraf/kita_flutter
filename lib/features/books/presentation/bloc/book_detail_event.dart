part of 'book_detail_bloc.dart';

sealed class BookDetailEvent {
  const BookDetailEvent();
}

final class BookDetailRequested extends BookDetailEvent {
  const BookDetailRequested({required this.bookId});

  final String bookId;
}
