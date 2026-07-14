import '../models/book.dart';

abstract class BookRepository {
  Future<({List<Book> books, int total})> getBooks({
    String? query,
    String? category,
    int page = 1,
    int perPage = 20,
  });

  Future<Book?> getBookById(String id);
  Future<int> getAvailability(String id);
}
