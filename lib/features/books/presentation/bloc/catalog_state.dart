part of 'catalog_bloc.dart';

sealed class CatalogState {
  const CatalogState();
}

final class CatalogInitial extends CatalogState {
  const CatalogInitial();
}

final class CatalogLoading extends CatalogState {
  const CatalogLoading();
}

final class CatalogReady extends CatalogState {
  const CatalogReady({required this.books, this.total = 0});

  final List<Book> books;
  final int total;
}

final class CatalogError extends CatalogState {
  const CatalogError({required this.message});

  final String message;
}
