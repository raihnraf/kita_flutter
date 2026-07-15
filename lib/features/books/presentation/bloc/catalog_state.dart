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
    this.page = 1,
    this.hasReachedMax = false,
    this.isLoadMoreRunning = false,
    this.query,
    this.category,
  });

  final List<Book> books;
  final int total;
  final BookSortMode sortMode;
  final int page;
  final bool hasReachedMax;
  final bool isLoadMoreRunning;
  final String? query;
  final String? category;

  @override
  final List<String> categories;

  CatalogReady copyWith({
    List<Book>? books,
    int? total,
    BookSortMode? sortMode,
    List<String>? categories,
    int? page,
    bool? hasReachedMax,
    bool? isLoadMoreRunning,
    String? query,
    String? category,
  }) {
    return CatalogReady(
      books: books ?? this.books,
      total: total ?? this.total,
      sortMode: sortMode ?? this.sortMode,
      categories: categories ?? this.categories,
      page: page ?? this.page,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadMoreRunning: isLoadMoreRunning ?? this.isLoadMoreRunning,
      query: query ?? this.query,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props => [
        books,
        total,
        sortMode,
        categories,
        page,
        hasReachedMax,
        isLoadMoreRunning,
        query,
        category,
      ];
}

final class CatalogError extends CatalogState {
  const CatalogError({required this.message, this.categories = const []});

  final String message;

  @override
  final List<String> categories;

  @override
  List<Object?> get props => [message, categories];
}
