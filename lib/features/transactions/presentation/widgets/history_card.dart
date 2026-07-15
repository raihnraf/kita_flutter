import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/book_cover_widget.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../domain/models/transaction.dart';

class HistoryCard extends StatelessWidget {
  const HistoryCard({required this.transaction, super.key});

  final HistoryTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isCancelled = transaction.status == TransactionStatus.cancelled;

    return Opacity(
      opacity: isCancelled ? 0.75 : 1.0,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: transaction.status == TransactionStatus.returnedLate
                ? AppColors.errorContainer
                : AppColors.surfaceVariant,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 72,
              height: 104,
              child: BookCoverWidget(
                titleInitial: transaction.book.titleInitial,
                coverUrl: transaction.book.coverUrl,
                borderRadius: 8,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          transaction.book.title,
                          style: textTheme.titleMedium?.copyWith(
                            decoration: isCancelled
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: AppColors.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      StatusBadge(status: transaction.status),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    transaction.book.author,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (_hasDetailRow) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Divider(
                      height: 1,
                      color: AppColors.surfaceVariant,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildDetailRow(textTheme),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool get _hasDetailRow {
    switch (transaction.status) {
      case TransactionStatus.active:
      case TransactionStatus.returned:
      case TransactionStatus.returnedLate:
      case TransactionStatus.pending:
        return true;
      default:
        return false;
    }
  }

  Widget _buildDetailRow(TextTheme textTheme) {
    switch (transaction.status) {
      case TransactionStatus.active:
        return _ActiveInfoRow(
          borrowDate: transaction.borrowDate,
          dueDate: transaction.dueDate,
        );
      case TransactionStatus.returned:
        return _DateRangeRow(
          borrowDate: transaction.borrowDate,
          returnDate: transaction.returnDate,
        );
      case TransactionStatus.returnedLate:
        return _LateInfoRow(
          lateDays: transaction.lateDays ?? 0,
          fineAmountCents: transaction.fineAmountCents ?? 0,
        );
      case TransactionStatus.pending:
        return Text(
          'Menunggu persetujuan admin',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}

class _ActiveInfoRow extends StatelessWidget {
  const _ActiveInfoRow({this.borrowDate, this.dueDate});

  final DateTime? borrowDate;
  final DateTime? dueDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dipinjam: ${_fmtDate(borrowDate)}',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Jatuh tempo: ${_fmtDate(dueDate)}',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  static String _fmtDate(DateTime? d) {
    if (d == null) return '--';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _DateRangeRow extends StatelessWidget {
  const _DateRangeRow({this.borrowDate, this.returnDate});

  final DateTime? borrowDate;
  final DateTime? returnDate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dipinjam: ${_fmtDate(borrowDate)}',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Kembali: ${_fmtDate(returnDate)}',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  static String _fmtDate(DateTime? d) {
    if (d == null) return '--';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

class _LateInfoRow extends StatelessWidget {
  const _LateInfoRow({
    required this.lateDays,
    required this.fineAmountCents,
  });

  final int lateDays;
  final int fineAmountCents;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rupiah = (fineAmountCents / 100)
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Telat $lateDays Hari',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        Text(
          'Denda: Rp $rupiah',
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.error,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
