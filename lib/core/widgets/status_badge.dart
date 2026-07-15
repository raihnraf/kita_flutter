import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../features/transactions/domain/models/transaction.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final TransactionStatus status;

  @override
  Widget build(BuildContext context) {
    final config = _statusConfig(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: config.backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (config.icon != null) ...[
            Icon(config.icon, size: 14, color: config.foregroundColor),
            const SizedBox(width: AppSpacing.xxs),
          ],
          Text(
            config.label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: config.foregroundColor,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                ),
          ),
        ],
      ),
    );
  }

  _StatusConfig _statusConfig(TransactionStatus status) {
    switch (status) {
      case TransactionStatus.pending:
        return const _StatusConfig(
          label: 'PENDING',
          icon: Icons.sync,
          backgroundColor: Color(0xFFFFDDB8),
          foregroundColor: Color(0xFF2A1700),
        );
      case TransactionStatus.active:
        return const _StatusConfig(
          label: 'ACTIVE',
          icon: Icons.check_circle_outline,
          backgroundColor: AppColors.successContainer,
          foregroundColor: AppColors.successForeground,
        );
      case TransactionStatus.returnPending:
        return const _StatusConfig(
          label: 'Memproses pengembalian...',
          icon: Icons.sync,
          backgroundColor: Color(0xFFFEF3C7),
          foregroundColor: Color(0xFF92400E),
        );
      case TransactionStatus.returned:
        return const _StatusConfig(
          label: 'RETURNED',
          icon: Icons.check_circle,
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: AppColors.onPrimaryContainer,
        );
      case TransactionStatus.returnedLate:
        return const _StatusConfig(
          label: 'RETURNED_LATE',
          icon: Icons.error,
          backgroundColor: AppColors.errorContainer,
          foregroundColor: AppColors.error,
        );
      case TransactionStatus.cancelled:
        return const _StatusConfig(
          label: 'CANCELLED',
          icon: Icons.cancel,
          backgroundColor: AppColors.surfaceVariant,
          foregroundColor: AppColors.onSurfaceVariant,
        );
    }
  }
}

class _StatusConfig {
  const _StatusConfig({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
}
