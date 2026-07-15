import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../domain/models/book.dart';
import '../bloc/catalog_bloc.dart';
import '../widgets/book_card.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CatalogBloc(
        bookRepository: context.read(),
      )..add(const CatalogLoaded()),
      child: const _CatalogView(),
    );
  }
}

class _CatalogView extends StatefulWidget {
  const _CatalogView();

  @override
  State<_CatalogView> createState() => _CatalogViewState();
}

class _CatalogViewState extends State<_CatalogView> {
  String _selectedCategory = 'Semua';
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  Timer? _debounce;
  DashboardRefreshNotifier? _refreshNotifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshNotifier = context.read<DashboardRefreshNotifier>();
      _refreshNotifier?.addListener(_onRefresh);
    });
  }

  @override
  void dispose() {
    _refreshNotifier?.removeListener(_onRefresh);
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _dispatchLoad({String? query, String? category}) {
    context.read<CatalogBloc>().add(
          CatalogLoaded(query: query, category: category),
        );
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _dispatchLoad(
        query: query.isNotEmpty ? query : null,
        category: _selectedCategory != 'Semua' ? _selectedCategory : null,
      );
    });
  }

  Future<void> _onRefresh() async {
    _debounce?.cancel();
    final query = _searchController.text;
    final bloc = context.read<CatalogBloc>();
    bloc.add(CatalogLoaded(
      query: query.isNotEmpty ? query : null,
      category: _selectedCategory != 'Semua' ? _selectedCategory : null,
    ));
    await bloc.stream.firstWhere((s) => s is! CatalogLoading);
  }

  void _showSortSheet(BuildContext context, BookSortMode currentMode) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  child: Text(
                    'Urutkan',
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                ...BookSortMode.values.map((mode) {
                  final isActive = currentMode == mode;
                  return ListTile(
                    leading: isActive
                        ? const Icon(Icons.check, color: AppColors.primary)
                        : const SizedBox(width: 24),
                    title: Text(mode.label),
                    titleTextStyle:
                        Theme.of(sheetContext).textTheme.bodyLarge?.copyWith(
                              color: isActive
                                  ? AppColors.primary
                                  : AppColors.onSurface,
                            ),
                    onTap: () {
                      Navigator.pop(sheetContext);
                      context
                          .read<CatalogBloc>()
                          .add(CatalogSortChanged(sortMode: mode));
                    },
                  );
                }),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PustakaLite'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: const InputDecoration(
                      hintText: 'Cari judul, penulis...',
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.onSurfaceVariant,
                        size: 20,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      border: UnderlineInputBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        borderSide: BorderSide(
                          color: AppColors.outlineVariant,
                          width: 2,
                        ),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        borderSide: BorderSide(
                          color: AppColors.outlineVariant,
                        ),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: _onSearchChanged,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                BlocBuilder<CatalogBloc, CatalogState>(
                  builder: (context, state) {
                    final sortMode = state is CatalogReady
                        ? state.sortMode
                        : BookSortMode.default_;
                    return InkWell(
                      onTap: () => _showSortSheet(context, sortMode),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: sortMode != BookSortMode.default_
                              ? AppColors.primaryContainer
                              : AppColors.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.tune,
                          color: sortMode != BookSortMode.default_
                              ? AppColors.onPrimaryContainer
                              : AppColors.onSecondaryContainer,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          BlocBuilder<CatalogBloc, CatalogState>(
            builder: (context, state) {
              final categories = ['Semua', ...state.categories];

              return SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  children: [
                    for (int i = 0; i < categories.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.xs),
                      _buildCategoryChip(
                          context, categories.elementAt(i)),
                    ],
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: BlocBuilder<CatalogBloc, CatalogState>(
              builder: (context, state) {
                return switch (state) {
                  CatalogInitial() => const SizedBox.shrink(),
                  CatalogLoading() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  CatalogReady(:final books, :final total) =>
                    _buildBookList(context, books, total),
                  CatalogError(:final message) =>
                    _buildErrorState(message),
                };
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookList(
    BuildContext context,
    List<Book> books,
    int total,
  ) {
    if (books.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: books.length + 1,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                bottom: AppSpacing.xs,
              ),
              child: Text(
                'Menampilkan ${books.length} dari $total buku',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
            );
          }
          final book = books[index - 1];
          return BookCard(
            book: book,
            onTap: () => _openDetail(context, book),
            onBorrow:
                book.isAvailable ? () => _openDetail(context, book) : null,
          );
        },
      ),
    );
  }

  Widget _buildCategoryChip(BuildContext context, String label) {
    final isActive = _selectedCategory == label;

    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = label);
        final query = _searchController.text;
        _dispatchLoad(
          query: query.isNotEmpty ? query : null,
          category: label != 'Semua' ? label : null,
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color:
              isActive ? AppColors.primaryContainer : AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: isActive
              ? null
              : Border.all(color: AppColors.outlineVariant),
          boxShadow: isActive
              ? const [
                  BoxShadow(
                    color: Color(0x1F000000),
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: isActive
                    ? AppColors.onPrimaryContainer
                    : AppColors.onSurfaceVariant,
              ),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, Book book) {
    context.pushNamed(
      AppRouteName.bookDetail,
      pathParameters: {'bookId': book.id},
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.library_books_outlined,
            size: 64,
            color: AppColors.onSurfaceVariant.withOpacity(0.4),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Tidak ada buku ditemukan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Coba ubah kata kunci atau kategori',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant.withOpacity(0.7),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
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
              'Gagal memuat katalog',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant.withOpacity(0.7),
                  ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: _onRefresh,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
