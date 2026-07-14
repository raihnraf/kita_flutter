import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';

part 'catalog_event.dart';
part 'catalog_state.dart';

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc({required BookRepository bookRepository})
      : _bookRepository = bookRepository,
        super(const CatalogInitial()) {
    on<CatalogLoaded>(_onLoaded);
  }

  final BookRepository _bookRepository;

  Future<void> _onLoaded(
    CatalogLoaded event,
    Emitter<CatalogState> emit,
  ) async {
    emit(const CatalogLoading());
    try {
      final result = await _bookRepository.getBooks(
        query: event.query,
        category: event.category,
      );
      emit(CatalogReady(books: result.books, total: result.total));
    } catch (e) {
      emit(CatalogError(message: e.toString()));
    }
  }
}
