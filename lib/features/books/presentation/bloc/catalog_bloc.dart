import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';

part 'catalog_event.dart';
part 'catalog_state.dart';

enum BookSortMode { default_, titleAsc, titleDesc, authorAsc, authorDesc }

extension BookSortModeLabel on BookSortMode {
  String get label => switch (this) {
        BookSortMode.default_ => 'Default',
        BookSortMode.titleAsc => 'Judul A-Z',
        BookSortMode.titleDesc => 'Judul Z-A',
        BookSortMode.authorAsc => 'Penulis A-Z',
        BookSortMode.authorDesc => 'Penulis Z-A',
      };
}

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc({required BookRepository bookRepository})
      : _bookRepository = bookRepository,
        super(const CatalogInitial()) {
    on<CatalogLoaded>(_onLoaded);
    on<CatalogSortChanged>(_onSortChanged);
    on<CatalogNextPageRequested>(_onNextPageRequested);
  }

  final BookRepository _bookRepository;

  void _onSortChanged(
    CatalogSortChanged event,
    Emitter<CatalogState> emit,
  ) {
    final current = state;
    if (current is! CatalogReady) return;
    emit(current.copyWith(
      books: _applySort(current.books, event.sortMode),
      sortMode: event.sortMode,
    ));
  }

  Future<void> _onLoaded(
    CatalogLoaded event,
    Emitter<CatalogState> emit,
  ) async {
    final prevReady = state is CatalogReady ? state as CatalogReady : null;
    final prevCategories = state.categories;
    emit(CatalogLoading(categories: prevCategories));
    try {
      final result = await _bookRepository.getBooks(
        query: event.query,
        category: event.category,
      );
      final sortMode = prevReady?.sortMode ?? BookSortMode.default_;
      final sorted = _applySort(result.books, sortMode);
      final isFiltered = (event.query != null && event.query!.isNotEmpty) ||
          (event.category != null && event.category!.isNotEmpty);
      final categories = isFiltered && prevCategories.isNotEmpty
          ? prevCategories
          : _extractCategories(result.books);
      emit(CatalogReady(
        books: sorted,
        total: result.total,
        sortMode: sortMode,
        categories: categories,
        page: 1,
        hasReachedMax: result.books.length >= result.total,
        isLoadMoreRunning: false,
        query: event.query,
        category: event.category,
      ));
    } on AppException catch (e) {
      emit(CatalogError(
        message: e.message,
        categories: prevCategories,
      ));
    } catch (e) {
      emit(CatalogError(
        message: 'Terjadi kesalahan yang tidak diketahui',
        categories: prevCategories,
      ));
    }
  }

  Future<void> _onNextPageRequested(
    CatalogNextPageRequested event,
    Emitter<CatalogState> emit,
  ) async {
    final current = state;
    if (current is! CatalogReady) return;
    if (current.hasReachedMax || current.isLoadMoreRunning) return;

    emit(current.copyWith(isLoadMoreRunning: true));

    try {
      final nextPage = current.page + 1;
      final result = await _bookRepository.getBooks(
        query: current.query,
        category: current.category,
        page: nextPage,
      );

      final newBooks = List<Book>.from(current.books)..addAll(result.books);
      final sortedBooks = _applySort(newBooks, current.sortMode);

      emit(current.copyWith(
        books: sortedBooks,
        page: nextPage,
        total: result.total,
        hasReachedMax: newBooks.length >= result.total || result.books.isEmpty,
        isLoadMoreRunning: false,
      ));
    } catch (_) {
      emit(current.copyWith(isLoadMoreRunning: false));
    }
  }

  List<Book> _applySort(List<Book> books, BookSortMode mode) {
    if (mode == BookSortMode.default_) return books;
    final sorted = List<Book>.of(books);
    switch (mode) {
      case BookSortMode.titleAsc:
        sorted.sort(
            (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case BookSortMode.titleDesc:
        sorted.sort(
            (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()));
      case BookSortMode.authorAsc:
        sorted.sort((a, b) =>
            a.author.toLowerCase().compareTo(b.author.toLowerCase()));
      case BookSortMode.authorDesc:
        sorted.sort((a, b) =>
            b.author.toLowerCase().compareTo(a.author.toLowerCase()));
      case BookSortMode.default_:
        break;
    }
    return sorted;
  }

  List<String> _extractCategories(List<Book> books) {
    final categories = <String>{};
    for (final book in books) {
      if (book.category.isNotEmpty) {
        categories.add(book.category);
      }
    }
    return categories.toList()..sort();
  }
}
