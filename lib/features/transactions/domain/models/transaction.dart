import 'package:equatable/equatable.dart';

import '../../../books/domain/models/book.dart';

enum TransactionStatus {
  pending,
  active,
  returnPending,
  returned,
  returnedLate,
  cancelled,
}

class Loan extends Equatable {
  const Loan({
    required this.id,
    required this.book,
    required this.dueDate,
    required this.status,
    this.fineAmountCents,
    this.lateDays,
    this.borrowDate,
    this.returnDate,
  });

  final String id;
  final Book book;
  final DateTime dueDate;
  final TransactionStatus status;
  final int? fineAmountCents;
  final int? lateDays;
  final DateTime? borrowDate;
  final DateTime? returnDate;

  @override
  List<Object?> get props => [
        id,
        book,
        dueDate,
        status,
        fineAmountCents,
        lateDays,
        borrowDate,
        returnDate,
      ];
}

class HistoryTransaction extends Equatable {
  const HistoryTransaction({
    required this.id,
    required this.book,
    required this.status,
    this.fineAmountCents,
    this.lateDays,
    this.borrowDate,
    this.returnDate,
    this.dueDate,
  });

  final String id;
  final Book book;
  final TransactionStatus status;
  final int? fineAmountCents;
  final int? lateDays;
  final DateTime? borrowDate;
  final DateTime? returnDate;
  final DateTime? dueDate;

  @override
  List<Object?> get props => [
        id,
        book,
        status,
        fineAmountCents,
        lateDays,
        borrowDate,
        returnDate,
        dueDate,
      ];
}
