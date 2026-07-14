import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/book_cover_widget.dart';
import '../../domain/models/book.dart';

class BookCard extends StatelessWidget {
  const BookCard({
    required this.book,
    this.onTap,
    this.onBorrow,
    super.key,
  });

  final Book book;
  final VoidCallback? onTap;
  final VoidCallback? onBorrow;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.surfaceVariant.withOpacity(0.3),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 140,
              child: BookCoverWidget(
                titleInitial: book.titleInitial,
                coverUrl: book.coverUrl,
                borderRadius: 0,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.category,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      book.title,
                      style: textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      book.author,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        _buildStockBadge(context),
                        const Spacer(),
                        _buildActionButton(context),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStockBadge(BuildContext context) {
    if (book.stock == 0) {
      return const _StockBadge(
        label: 'Stok Habis',
        dotColor: Color(0xFF64748B),
        backgroundColor: Color(0xFFF1F5F9),
        foregroundColor: Color(0xFF475569),
      );
    }
    if (book.stock == 1) {
      return const _StockBadge(
        label: 'Sisa 1',
        dotColor: Color(0xFFD97706),
        backgroundColor: AppColors.warningContainer,
        foregroundColor: AppColors.warningForeground,
      );
    }
    return _StockBadge(
      label: 'Stok: ${book.stock}',
      dotColor: const Color(0xFF059669),
      backgroundColor: AppColors.successContainer,
      foregroundColor: AppColors.successForeground,
    );
  }

  Widget _buildActionButton(BuildContext context) {
    if (book.stock == 0) {
      return const Icon(
        Icons.block,
        size: 20,
        color: Color(0x8099A1A6),
      );
    }

    return IconButton(
      onPressed: onBorrow,
      icon: const Icon(Icons.add_circle_outline, size: 20),
      color: AppColors.primary,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
    );
  }
}

class _StockBadge extends StatelessWidget {
  const _StockBadge({
    required this.label,
    required this.dotColor,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color dotColor;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: foregroundColor,
                ),
          ),
        ],
      ),
    );
  }
}
