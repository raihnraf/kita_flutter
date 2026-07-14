class BookDTO {
  const BookDTO({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    this.isbn,
    this.publisher,
    required this.stock,
    this.coverUrl,
    required this.synopsis,
  });

  factory BookDTO.fromJson(Map<String, dynamic> json) {
    return BookDTO(
      id: '${json['id']}',
      title: json['title'] as String? ?? '',
      author: json['author'] as String? ?? '',
      category: json['category'] as String? ?? '',
      isbn: json['isbn'] as String?,
      publisher: json['publisher'] as String?,
      stock: json['stock'] as int? ?? 0,
      coverUrl: json['cover_url'] as String?,
      synopsis: json['synopsis'] as String? ?? '',
    );
  }

  final String id;
  final String title;
  final String author;
  final String category;
  final String? isbn;
  final String? publisher;
  final int stock;
  final String? coverUrl;
  final String synopsis;
}
