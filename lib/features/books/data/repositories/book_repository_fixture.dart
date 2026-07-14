import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';

class BookRepositoryFixture implements BookRepository {
  @override
  Future<({List<Book> books, int total})> getBooks({
    String? query,
    String? category,
    int page = 1,
    int perPage = 20,
  }) async {
    var books = _source;

    if (category != null && category != 'Semua') {
      books = books
          .where((b) => b.category.toLowerCase().contains(category.toLowerCase()))
          .toList();
    }

    if (query != null && query.isNotEmpty) {
      final lower = query.toLowerCase();
      books = books
          .where((b) =>
              b.title.toLowerCase().contains(lower) ||
              b.author.toLowerCase().contains(lower))
          .toList();
    }

    final total = books.length;
    final start = (page - 1) * perPage;
    final paged = books.skip(start).take(perPage).toList();

    return (books: paged, total: total);
  }

  @override
  Future<Book?> getBookById(String id) async {
    try {
      return _source.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<int> getAvailability(String id) async {
    final book = await getBookById(id);
    return book?.stock ?? 0;
  }
}

const _source = [
  Book(
    id: 'book-1',
    title: 'Bumi Manusia',
    author: 'Pramoedya Ananta Toer',
    category: 'Fiksi Sejarah',
    isbn: '9789799731235',
    publisher: 'Lentera Dipantara',
    stock: 5,
    coverUrl: null,
    synopsis:
        'Bumi Manusia adalah novel karya Pramoedya Ananta Toer yang menceritakan kisah Minke, '
        'seorang pemuda pribumi yang berkesempatan bersekolah di HBS (sekolah untuk orang Eropa). '
        'Ia jatuh cinta pada Annelies, putri Nyai Ontosoroh, seorang gundik yang cerdas dan mandiri. '
        'Novel ini menyoroti ketidakadilan sosial, rasialisme, dan perjuangan kelas di era kolonial '
        'Hindia Belanda, serta pencarian identitas dan kebebasan.',
  ),
  Book(
    id: 'book-2',
    title: 'Harry Potter dan Batu Bertuah',
    author: 'J.K. Rowling',
    category: 'Fantasi',
    stock: 0,
    coverUrl: null,
    synopsis: '',
  ),
  Book(
    id: 'book-3',
    title: 'Sapiens: Riwayat Singkat Umat Manusia',
    author: 'Yuval Noah Harari',
    category: 'Sains & Sejarah',
    stock: 1,
    coverUrl: null,
    synopsis: '',
  ),
  Book(
    id: 'book-4',
    title: 'Filosofi Teras',
    author: 'Henry Manampiring',
    category: 'Filsafat',
    stock: 2,
    coverUrl: null,
    synopsis: '',
  ),
  Book(
    id: 'book-5',
    title: 'Dune',
    author: 'Frank Herbert',
    category: 'Fiksi Ilmiah',
    stock: 3,
    coverUrl: null,
    synopsis: '',
  ),
  Book(
    id: 'book-6',
    title: 'Hujan Bulan Juni',
    author: 'Sapardi Djoko Damono',
    category: 'Puisi',
    stock: 4,
    coverUrl: null,
    synopsis: '',
  ),
  Book(
    id: 'book-7',
    title: 'The Glass Cities',
    author: 'Paul Auster',
    category: 'Fiksi',
    stock: 2,
    coverUrl: null,
    synopsis: '',
  ),
];
