part of 'book_detail_bloc.dart';

sealed class BookDetailState {
  const BookDetailState();
}

final class BookDetailInitial extends BookDetailState {
  const BookDetailInitial();
}

final class BookDetailLoading extends BookDetailState {
  const BookDetailLoading();
}

final class BookDetailReady extends BookDetailState {
  const BookDetailReady({required this.book});

  final Book book;
}

final class BookDetailError extends BookDetailState {
  const BookDetailError({required this.message});

  final String message;
}
