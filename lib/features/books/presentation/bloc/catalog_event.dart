part of 'catalog_bloc.dart';

sealed class CatalogEvent {
  const CatalogEvent();
}

final class CatalogLoaded extends CatalogEvent {
  const CatalogLoaded({this.query, this.category});

  final String? query;
  final String? category;
}

final class CatalogSortChanged extends CatalogEvent {
  const CatalogSortChanged({required this.sortMode});

  final BookSortMode sortMode;
}

final class CatalogNextPageRequested extends CatalogEvent {
  const CatalogNextPageRequested();
}
