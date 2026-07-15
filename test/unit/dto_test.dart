import 'package:flutter_test/flutter_test.dart';
import 'package:kita_flutter/features/auth/data/dto/auth_token_dto.dart';
import 'package:kita_flutter/features/books/data/dto/book_dto.dart';
import 'package:kita_flutter/features/profile/data/dto/profile_user_dto.dart';
import 'package:kita_flutter/features/transactions/data/dto/transaction_dto.dart';

void main() {
  group('AuthTokenDTO', () {
    test('fromJson parses access_token and refresh_token', () {
      final json = {
        'access_token': 'abc123',
        'refresh_token': 'xyz789',
      };

      final dto = AuthTokenDTO.fromJson(json);

      expect(dto.accessToken, 'abc123');
      expect(dto.refreshToken, 'xyz789');
    });

    test('fromJson handles missing refresh_token', () {
      final json = {'access_token': 'abc123'};

      final dto = AuthTokenDTO.fromJson(json);

      expect(dto.accessToken, 'abc123');
      expect(dto.refreshToken, isNull);
    });
  });

  group('ProfileUserDTO', () {
    test('fromJson parses all fields', () {
      final json = {
        'full_name': 'Budi Santoso',
        'email': 'budi@email.com',
        'active_loans_count': 2,
      };

      final dto = ProfileUserDTO.fromJson(json);

      expect(dto.fullName, 'Budi Santoso');
      expect(dto.email, 'budi@email.com');
      expect(dto.activeLoansCount, 2);
    });

    test('fromJson defaults missing fields', () {
      final dto = ProfileUserDTO.fromJson({});

      expect(dto.fullName, '');
      expect(dto.email, '');
      expect(dto.activeLoansCount, 0);
    });
  });

  group('BookDTO', () {
    test('fromJson parses all fields', () {
      final json = {
        'id': 1,
        'title': 'Bumi Manusia',
        'author': 'Pramoedya Ananta Toer',
        'category': 'Fiksi Sejarah',
        'isbn': '9789799731235',
        'publisher': 'Lentera Dipantara',
        'stock': 5,
        'cover_url': 'http://example.com/cover.jpg',
        'synopsis': 'Novel tentang Minke...',
      };

      final dto = BookDTO.fromJson(json);

      expect(dto.id, '1');
      expect(dto.title, 'Bumi Manusia');
      expect(dto.author, 'Pramoedya Ananta Toer');
      expect(dto.category, 'Fiksi Sejarah');
      expect(dto.isbn, '9789799731235');
      expect(dto.publisher, 'Lentera Dipantara');
      expect(dto.stock, 5);
      expect(dto.coverUrl, 'http://example.com/cover.jpg');
      expect(dto.synopsis, 'Novel tentang Minke...');
    });

    test('fromJson defaults missing fields', () {
      final dto = BookDTO.fromJson({});

      expect(dto.id, 'null');
      expect(dto.title, '');
      expect(dto.author, '');
      expect(dto.category, '');
      expect(dto.isbn, isNull);
      expect(dto.publisher, isNull);
      expect(dto.stock, 0);
      expect(dto.coverUrl, isNull);
      expect(dto.synopsis, '');
    });

    test('fromJson handles nullable cover_url and isbn', () {
      final json = {
        'id': 2,
        'title': 'Test Book',
        'author': 'Author',
        'category': 'Fiksi',
        'stock': 3,
        'synopsis': 'A test.',
      };

      final dto = BookDTO.fromJson(json);

      expect(dto.isbn, isNull);
      expect(dto.coverUrl, isNull);
      expect(dto.publisher, isNull);
    });
  });

  group('TransactionDTO', () {
    test('fromJson parses active loan with book snapshot', () {
      final json = {
        'id': 'txn-1',
        'status': 'ACTIVE',
        'borrow_date': '2024-01-15T00:00:00Z',
        'due_date': '2024-01-29T00:00:00Z',
        'book_snapshot': {
          'id': 1,
          'title': 'Bumi Manusia',
          'author': 'Pramoedya',
          'category': 'Fiksi',
          'stock': 3,
          'synopsis': '',
        },
      };

      final dto = TransactionDTO.fromJson(json);

      expect(dto.id, 'txn-1');
      expect(dto.status, 'ACTIVE');
      expect(dto.borrowDate, '2024-01-15T00:00:00Z');
      expect(dto.dueDate, '2024-01-29T00:00:00Z');
      expect(dto.returnDate, isNull);
      expect(dto.bookSnapshot, isNotNull);
      expect(dto.bookSnapshot!.title, 'Bumi Manusia');
    });

    test('fromJson parses active loan with backend keys (book and borrowed_at/due_at)', () {
      final json = {
        'id': 'txn-backend',
        'status': 'ACTIVE',
        'borrowed_at': '2024-01-15T00:00:00Z',
        'due_at': '2024-01-29T00:00:00Z',
        'book': {
          'id': 'book-123',
          'isbn': '9789799731234',
          'title': 'Bumi Manusia',
          'author': 'Pramoedya Ananta Toer',
          'cover_url': 'https://covers.openlibrary.org/b/isbn/9789799731234-L.jpg',
        },
      };

      final dto = TransactionDTO.fromJson(json);

      expect(dto.id, 'txn-backend');
      expect(dto.status, 'ACTIVE');
      expect(dto.borrowDate, '2024-01-15T00:00:00Z');
      expect(dto.dueDate, '2024-01-29T00:00:00Z');
      expect(dto.returnDate, isNull);
      expect(dto.bookSnapshot, isNotNull);
      expect(dto.bookSnapshot!.id, 'book-123');
      expect(dto.bookSnapshot!.isbn, '9789799731234');
      expect(dto.bookSnapshot!.title, 'Bumi Manusia');
      expect(dto.bookSnapshot!.author, 'Pramoedya Ananta Toer');
      expect(dto.bookSnapshot!.coverUrl, 'https://covers.openlibrary.org/b/isbn/9789799731234-L.jpg');
    });

    test('fromJson parses returned late with fine', () {
      final json = {
        'id': 'txn-2',
        'status': 'RETURNED_LATE',
        'borrow_date': '2024-01-01T00:00:00Z',
        'return_date': '2024-02-05T00:00:00Z',
        'late_days': 3,
        'fine_amount_cents': 500000,
        'book_snapshot': {
          'id': 2,
          'title': 'Dune',
          'author': 'Frank Herbert',
          'category': 'Fiksi',
          'stock': 1,
          'synopsis': '',
        },
      };

      final dto = TransactionDTO.fromJson(json);

      expect(dto.status, 'RETURNED_LATE');
      expect(dto.lateDays, 3);
      expect(dto.fineAmountCents, 500000);
      expect(dto.returnDate, '2024-02-05T00:00:00Z');
    });

    test('fromJson handles null book_snapshot', () {
      final json = {
        'id': 'txn-3',
        'status': 'PENDING',
      };

      final dto = TransactionDTO.fromJson(json);

      expect(dto.bookSnapshot, isNull);
      expect(dto.borrowDate, isNull);
      expect(dto.dueDate, isNull);
    });
  });
}
