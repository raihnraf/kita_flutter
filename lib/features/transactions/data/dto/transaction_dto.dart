import '../../../books/data/dto/book_dto.dart';

class TransactionDTO {
  const TransactionDTO({
    required this.id,
    required this.status,
    this.bookSnapshot,
    this.borrowDate,
    this.dueDate,
    this.returnDate,
    this.fineAmountCents,
    this.lateDays,
  });

  factory TransactionDTO.fromJson(Map<String, dynamic> json) {
    return TransactionDTO(
      id: '${json['id']}',
      status: json['status'] as String? ?? '',
      bookSnapshot: (json['book'] ?? json['book_snapshot']) != null
          ? BookDTO.fromJson((json['book'] ?? json['book_snapshot']) as Map<String, dynamic>)
          : null,
      borrowDate: (json['borrow_date'] ?? json['borrowed_at']) as String?,
      dueDate: (json['due_date'] ?? json['due_at']) as String?,
      returnDate: (json['return_date'] ?? json['returned_at']) as String?,
      fineAmountCents: json['fine_amount_cents'] as int?,
      lateDays: json['late_days'] as int?,
    );
  }

  final String id;
  final String status;
  final BookDTO? bookSnapshot;
  final String? borrowDate;
  final String? dueDate;
  final String? returnDate;
  final int? fineAmountCents;
  final int? lateDays;
}
