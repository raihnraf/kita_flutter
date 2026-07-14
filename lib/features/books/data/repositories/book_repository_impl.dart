import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../datasources/book_remote_data_source.dart';
import '../dto/book_dto.dart';

class BookRepositoryImpl implements BookRepository {
  BookRepositoryImpl({required BookRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final BookRemoteDataSource _remoteDataSource;

  @override
  Future<({List<Book> books, int total})> getBooks({
    String? query,
    String? category,
    int page = 1,
    int perPage = 20,
  }) async {
    final result = await _remoteDataSource.getBooks(
      query: query,
      category: category,
      page: page,
      perPage: perPage,
    );

    return (
      books: result.books.map(_toEntity).toList(),
      total: result.total,
    );
  }

  @override
  Future<Book?> getBookById(String id) async {
    final dto = await _remoteDataSource.getBookById(id);
    return _toEntity(dto);
  }

  @override
  Future<int> getAvailability(String id) async {
    return _remoteDataSource.getAvailability(id);
  }

  Book _toEntity(BookDTO dto) {
    return Book(
      id: dto.id,
      title: dto.title,
      author: dto.author,
      category: dto.category,
      isbn: dto.isbn,
      publisher: dto.publisher,
      stock: dto.stock,
      coverUrl: dto.coverUrl,
      synopsis: dto.synopsis,
    );
  }
}
