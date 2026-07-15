import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../bloc/active_loans_bloc.dart';
import '../cubit/return_cubit.dart';
import '../widgets/loan_card.dart';

class ActiveLoansPage extends StatelessWidget {
  const ActiveLoansPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ActiveLoansBloc(
            transactionRepository: context.read<TransactionRepository>(),
          )..add(const ActiveLoansRequested()),
        ),
        BlocProvider(
          create: (context) => ReturnCubit(
            transactionRepository: context.read<TransactionRepository>(),
            dashboardRefreshNotifier:
                context.read<DashboardRefreshNotifier>(),
            onCompleted: () {
              context.read<ActiveLoansBloc>().refresh();
            },
          ),
        ),
      ],
      child: const _LoansView(),
    );
  }
}

class _LoansView extends StatefulWidget {
  const _LoansView();

  @override
  State<_LoansView> createState() => _LoansViewState();
}

class _LoansViewState extends State<_LoansView> {
  DashboardRefreshNotifier? _refreshNotifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshNotifier = context.read<DashboardRefreshNotifier>();
      _refreshNotifier?.addListener(_refresh);
    });
  }

  @override
  void dispose() {
    _refreshNotifier?.removeListener(_refresh);
    super.dispose();
  }

  void _refresh() {
    if (mounted) {
      context.read<ActiveLoansBloc>().refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PustakaLite'),
      ),
      body: BlocBuilder<ActiveLoansBloc, ActiveLoansState>(
        builder: (context, state) {
          return switch (state) {
            ActiveLoansInitial() => const SizedBox.shrink(),
            ActiveLoansLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            ActiveLoansReady(:final loans) =>
              _buildLoanList(context, loans),
            ActiveLoansError(:final message) =>
              _buildErrorState(context, message),
          };
        },
      ),
    );
  }

  Widget _buildLoanList(BuildContext context, List<Loan> loans) {
    final returnState = context.watch<ReturnCubit>().state;
    final isReturnProcessing = returnState.status == ReturnStatus.submitting ||
        returnState.status == ReturnStatus.pendingRemote;

    return RefreshIndicator(
      onRefresh: () async {
        context.read<ActiveLoansBloc>().refresh();
      },
      child: ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.lg,
        ),
        children: [
          Text(
            'Pinjaman Aktif',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Buku yang sedang Anda pinjam saat ini.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (loans.isEmpty)
            const _EmptyState()
          else
            ...loans.map((loan) {
              final isThisLoanReturning = isReturnProcessing &&
                  loan.id == returnState.returningLoanId;
              final isLoanError = returnState.status == ReturnStatus.failed &&
                  loan.id == returnState.returningLoanId;

              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: LoanCard(
                  loan: loan,
                  isProcessing: isThisLoanReturning,
                  errorMessage:
                      isLoanError ? returnState.errorMessage : null,
                  onReturn: loan.status == TransactionStatus.active
                      ? () => context
                          .read<ReturnCubit>()
                          .returnBook(loan.id)
                      : null,
                ),
              );
            }),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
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
              'Gagal memuat pinjaman',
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
              onPressed: () {
                context.read<ActiveLoansBloc>().refresh();
              },
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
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
              Icons.auto_stories_outlined,
              size: 64,
              color: AppColors.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Belum ada pinjaman aktif',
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
