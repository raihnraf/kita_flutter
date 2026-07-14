import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/book_cover_widget.dart';
import '../../domain/models/transaction.dart';

class LoanCard extends StatelessWidget {
  const LoanCard({
    required this.loan,
    this.onReturn,
    this.isProcessing = false,
    this.errorMessage,
    super.key,
  });

  final Loan loan;
  final VoidCallback? onReturn;
  final bool isProcessing;
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isReturnPending = loan.status == TransactionStatus.returnPending;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 2),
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
              titleInitial: loan.book.titleInitial,
              coverUrl: loan.book.coverUrl,
              borderRadius: 8,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loan.book.title,
                  style: textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  loan.book.author,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.sm),
                _DueDateRow(dueDate: loan.dueDate),
                const SizedBox(height: AppSpacing.sm),
                if (isReturnPending || isProcessing)
                  _pendingReturnIndicator(context)
                else
                  _ReturnButton(onReturn: onReturn),
                if (errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    errorMessage!,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.error,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DueDateRow extends StatelessWidget {
  const _DueDateRow({required this.dueDate});

  final DateTime dueDate;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.calendar_today,
          size: 16,
          color: AppColors.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xxs),
        Text(
          'Jatuh tempo: ${_formatDate(dueDate)}',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

Widget _pendingReturnIndicator(BuildContext context) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppSpacing.xs,
    ),
    decoration: BoxDecoration(
      color: const Color(0xFFFEF3C7),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          'Memproses pengembalian...',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: const Color(0xFF92400E),
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    ),
  );
}

class _ReturnButton extends StatelessWidget {
  const _ReturnButton({this.onReturn});

  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onReturn,
      icon: const Icon(Icons.assignment_return, size: 18),
      label: const Text('Kembalikan'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.outline),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        textStyle: Theme.of(context).textTheme.labelLarge,
      ),
    );
  }
}
