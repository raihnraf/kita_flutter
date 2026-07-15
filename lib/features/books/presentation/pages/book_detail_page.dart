import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../../../core/widgets/book_cover_widget.dart';
import '../../../../features/transactions/domain/repositories/transaction_repository.dart';
import '../../domain/models/book.dart';
import '../../domain/repositories/book_repository.dart';
import '../bloc/book_detail_bloc.dart';
import '../cubit/borrow_cubit.dart';

class BookDetailPage extends StatelessWidget {
  const BookDetailPage({required this.bookId, super.key});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => BookDetailBloc(
            bookRepository: context.read<BookRepository>(),
          )..add(BookDetailRequested(bookId: bookId)),
        ),
        BlocProvider(
          create: (_) => BorrowCubit(
            transactionRepository: context.read<TransactionRepository>(),
            dashboardRefreshNotifier:
                context.read<DashboardRefreshNotifier>(),
          )..loadActiveLoans(),
        ),
      ],
      child: _DetailView(bookId: bookId),
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookDetailBloc, BookDetailState>(
      builder: (context, state) {
        return switch (state) {
          BookDetailInitial() => const SizedBox.shrink(),
          BookDetailLoading() => const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          BookDetailReady(:final book) => _BookDetailContent(book: book),
          BookDetailError(:final message) => Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppColors.error.withOpacity(0.7),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Gagal memuat detail buku',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(
                              color: AppColors.onSurfaceVariant
                                  .withOpacity(0.7),
                            ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton.icon(
                        onPressed: () {
                          context.read<BookDetailBloc>().add(
                                BookDetailRequested(bookId: bookId),
                              );
                        },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        };
      },
    );
  }
}

class _BookDetailContent extends StatelessWidget {
  const _BookDetailContent({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
               SliverAppBar(
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                pinned: true,
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      _CoverWidget(book: book),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        book.title,
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        book.author,
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: AppSpacing.xs,
                        children: [
                          _InfoChip(
                            icon: Icons.category,
                            label: book.category,
                            backgroundColor: AppColors.secondaryContainer,
                            foregroundColor: AppColors.onSecondaryContainer,
                          ),
                          _InfoChip(
                            icon: Icons.inventory_2,
                            label: 'Sisa ${book.stock}',
                            backgroundColor: AppColors.surfaceVariant,
                            foregroundColor: AppColors.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _InfoBar(
                        isbn: book.isbn,
                        publisher: book.publisher,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Sinopsis',
                        style: textTheme.titleLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        book.synopsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSurfaceVariant,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _BorrowBottomBar(book: book),
          ),
        ],
      ),
    );
  }
}

class _BorrowBottomBar extends StatelessWidget {
  const _BorrowBottomBar({required this.book});

  final Book book;

  static const _maxLoans = 3;

  @override
  Widget build(BuildContext context) {
    final borrowState = context.watch<BorrowCubit>().state;
    final outOfStock = !book.isAvailable;

    final (
      :activeLoanCount,
      :activeLoanCountLoaded,
      :activeLoanCountLoadFailed,
      :isProcessing,
      :isCompleted,
      :isFailed,
      :errorMessage,
    ) = switch (borrowState) {
      BorrowIdle s => (
        activeLoanCount: s.activeLoanCount,
        activeLoanCountLoaded: s.activeLoanCountLoaded,
        activeLoanCountLoadFailed: s.activeLoanCountLoadFailed,
        isProcessing: false,
        isCompleted: false,
        isFailed: false,
        errorMessage: null,
      ),
      BorrowSubmitting s => (
        activeLoanCount: s.activeLoanCount,
        activeLoanCountLoaded: true,
        activeLoanCountLoadFailed: false,
        isProcessing: true,
        isCompleted: false,
        isFailed: false,
        errorMessage: null,
      ),
      BorrowPending s => (
        activeLoanCount: s.activeLoanCount,
        activeLoanCountLoaded: true,
        activeLoanCountLoadFailed: false,
        isProcessing: true,
        isCompleted: false,
        isFailed: false,
        errorMessage: null,
      ),
      BorrowCompleted s => (
        activeLoanCount: s.activeLoanCount,
        activeLoanCountLoaded: true,
        activeLoanCountLoadFailed: false,
        isProcessing: false,
        isCompleted: true,
        isFailed: false,
        errorMessage: null,
      ),
      BorrowFailed s => (
        activeLoanCount: s.activeLoanCount,
        activeLoanCountLoaded: true,
        activeLoanCountLoadFailed: false,
        isProcessing: false,
        isCompleted: false,
        isFailed: true,
        errorMessage: s.errorMessage,
      ),
    };

    final isAlreadyBorrowed = borrowState.activeBookIds.contains(book.id);
    final atMaxLoans = activeLoanCount >= _maxLoans;
    final isDisabled = !activeLoanCountLoaded ||
        outOfStock ||
        atMaxLoans ||
        isProcessing ||
        isCompleted ||
        isAlreadyBorrowed;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainer,
        border: Border(
          top: BorderSide(color: Color(0x33BFC9C3)),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if ((isFailed && errorMessage != null) || activeLoanCountLoadFailed)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: Text(
                    activeLoanCountLoadFailed
                        ? 'Gagal memuat status peminjaman'
                        : errorMessage!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.error,
                        ),
                  ),
                ),
              if (isCompleted)
                const _StatusRow(
                  icon: Icons.check_circle,
                  label: 'Buku berhasil dipinjam',
                  color: AppColors.successForeground,
                )
              else if (isProcessing && !isCompleted)
                const _StatusRow(
                  icon: Icons.hourglass_empty,
                  label: 'Menunggu konfirmasi...',
                  color: AppColors.warningForeground,
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isAlreadyBorrowed
                          ? Icons.check_circle_outline
                          : atMaxLoans
                              ? Icons.warning_amber
                              : activeLoanCountLoadFailed
                                  ? Icons.error_outline
                                  : !activeLoanCountLoaded
                                      ? Icons.hourglass_empty
                                      : Icons.info,
                      size: 16,
                      color: isAlreadyBorrowed
                          ? AppColors.successForeground
                          : atMaxLoans || activeLoanCountLoadFailed
                              ? AppColors.warningForeground
                              : AppColors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      activeLoanCountLoadFailed
                          ? 'Gagal memuat status peminjaman.'
                          : !activeLoanCountLoaded
                              ? 'Memeriksa status peminjaman...'
                              : isAlreadyBorrowed
                                  ? 'Buku ini sedang Anda pinjam'
                                  : atMaxLoans
                                      ? 'Sudah mencapai maksimal 3 buku'
                                      : outOfStock
                                          ? 'Stok buku habis'
                                          : 'Maksimal pinjam 3 buku',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(
                            color: atMaxLoans || activeLoanCountLoadFailed
                                ? AppColors.warningForeground
                                : AppColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.sm),
              if (isCompleted)
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back, size: 18),
                  label: const Text('Kembali ke Katalog'),
                )
              else if (activeLoanCountLoadFailed)
                FilledButton.icon(
                  onPressed: () {
                    context.read<BorrowCubit>().loadActiveLoans();
                  },
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Coba Lagi'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                )
              else if (isFailed)
                FilledButton.icon(
                  onPressed: () {
                    context.read<BorrowCubit>().borrow(
                          book: book,
                        );
                  },
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Coba Lagi'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: isDisabled
                      ? null
                      : () {
                          context.read<BorrowCubit>().borrow(
                                book: book,
                              );
                        },
                  icon: isProcessing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.menu_book),
                  label: Text(
                    isProcessing
                        ? 'Memproses...'
                        : isAlreadyBorrowed
                            ? 'Sudah Dipinjam'
                            : 'Pinjam Buku',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
              ),
        ),
      ],
    );
  }
}

class _CoverWidget extends StatelessWidget {
  const _CoverWidget({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: BookCoverWidget(
        titleInitial: book.titleInitial,
        coverUrl: book.coverUrl,
        borderRadius: 16,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: foregroundColor),
          const SizedBox(width: 4),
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

class _InfoBar extends StatelessWidget {
  const _InfoBar({this.isbn, this.publisher});

  final String? isbn;
  final String? publisher;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppColors.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          _InfoRow(
            label: 'ISBN',
            value: isbn ?? '--',
            textTheme: textTheme,
          ),
          const SizedBox(height: AppSpacing.sm),
          _InfoRow(
            label: 'Penerbit',
            value: publisher ?? '--',
            textTheme: textTheme,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.textTheme,
  });

  final String label;
  final String value;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
