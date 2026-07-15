import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../domain/models/transaction.dart';
import '../bloc/history_bloc.dart';
import '../widgets/history_card.dart';
import '../../../../core/widgets/app_error_widget.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryBloc(
        transactionRepository: context.read(),
      )..add(const HistoryRequested()),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardRefreshNotifier>().addListener(_refresh);
    });
  }

  @override
  void dispose() {
    context.read<DashboardRefreshNotifier>().removeListener(_refresh);
    _scrollController.dispose();
    super.dispose();
  }

  void _refresh() {
    context.read<HistoryBloc>().add(const HistoryRequested());
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<HistoryBloc>().add(const HistoryNextPageRequested());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PustakaLite'),
      ),
      body: BlocBuilder<HistoryBloc, HistoryState>(
        builder: (context, state) {
          return switch (state) {
            HistoryInitial() => const SizedBox.shrink(),
            HistoryLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            HistoryReady(
              :final transactions,
              :final hasReachedMax,
              :final isLoadMoreRunning
            ) =>
              _buildHistoryList(
                context,
                transactions,
                hasReachedMax,
                isLoadMoreRunning,
              ),
            HistoryError(:final message) =>
              _buildErrorState(context, message),
          };
        },
      ),
    );
  }

  Widget _buildHistoryList(
    BuildContext context,
    List<HistoryTransaction> transactions,
    bool hasReachedMax,
    bool isLoadMoreRunning,
  ) {
    final hasLoader = !hasReachedMax || isLoadMoreRunning;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<HistoryBloc>().add(const HistoryRequested());
      },
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        itemCount: transactions.isEmpty
            ? 2
            : (transactions.length + 1 + (hasLoader ? 1 : 0)),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: Text(
                'Riwayat Transaksi',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            );
          }
          if (transactions.isEmpty) {
            return const _EmptyState();
          }
          if (index == transactions.length + 1) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          final tx = transactions[index - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: HistoryCard(transaction: tx),
          );
        },
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return AppErrorWidget(
      title: 'Gagal memuat riwayat',
      message: message,
      onRetry: _refresh,
      onRefresh: () async => _refresh(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.history_outlined,
              size: 64,
              color: AppColors.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Belum ada riwayat transaksi',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
