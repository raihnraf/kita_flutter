part of 'catalog_bloc.dart';

sealed class CatalogState extends Equatable {
  const CatalogState();

  List<String> get categories => const [];

  @override
  List<Object?> get props => [];
}

final class CatalogInitial extends CatalogState {
  const CatalogInitial();
}

final class CatalogLoading extends CatalogState {
  const CatalogLoading({this.categories = const []});

  @override
  final List<String> categories;

  @override
  List<Object?> get props => [categories];
}

final class CatalogReady extends CatalogState {
  const CatalogReady({
    required this.books,
    this.total = 0,
    this.sortMode = BookSortMode.default_,
    this.categories = const [],
  });

  final List<Book> books;
  final int total;
  final BookSortMode sortMode;

  @override
  final List<String> categories;

  CatalogReady copyWith({
    List<Book>? books,
    int? total,
    BookSortMode? sortMode,
    List<String>? categories,
  }) {
    return CatalogReady(
      books: books ?? this.books,
      total: total ?? this.total,
      sortMode: sortMode ?? this.sortMode,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [books, total, sortMode, categories];
}

final class CatalogError extends CatalogState {
  const CatalogError({required this.message, this.categories = const []});

  final String message;

  @override
  final List<String> categories;

  @override
  List<Object?> get props => [message, categories];
}
