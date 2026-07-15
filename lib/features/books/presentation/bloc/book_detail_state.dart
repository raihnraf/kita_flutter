part of 'book_detail_bloc.dart';

sealed class BookDetailState extends Equatable {
  const BookDetailState();

  @override
  List<Object?> get props => [];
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

  @override
  List<Object?> get props => [book];
}

final class BookDetailError extends BookDetailState {
  const BookDetailError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
