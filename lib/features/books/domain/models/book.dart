import 'package:equatable/equatable.dart';

class Book extends Equatable {
  const Book({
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

  final String id;
  final String title;
  final String author;
  final String category;
  final String? isbn;
  final String? publisher;
  final int stock;
  final String? coverUrl;
  final String synopsis;

  bool get isAvailable => stock > 0;

  String get titleInitial => title.isNotEmpty ? title[0].toUpperCase() : '?';

  @override
  List<Object?> get props => [
        id,
        title,
        author,
        category,
        isbn,
        publisher,
        stock,
        coverUrl,
        synopsis,
      ];
}
