import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/async_poller.dart';
import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../../../features/transactions/domain/models/transaction.dart';
import '../../../../features/transactions/domain/repositories/transaction_repository.dart';
import '../../domain/models/book.dart';

sealed class BorrowState {
  const BorrowState({
    required this.activeLoanCount,
    this.activeBookIds = const {},
  });

  final int activeLoanCount;
  final Set<String> activeBookIds;
}

final class BorrowIdle extends BorrowState {
  const BorrowIdle({
    super.activeLoanCount = 0,
    this.activeLoanCountLoaded = false,
    this.activeLoanCountLoadFailed = false,
    super.activeBookIds = const {},
  });

  final bool activeLoanCountLoaded;
  final bool activeLoanCountLoadFailed;
}

final class BorrowSubmitting extends BorrowState {
  const BorrowSubmitting({
    required super.activeLoanCount,
    required this.idempotencyKey,
    super.activeBookIds = const {},
  });

  final String idempotencyKey;
}

final class BorrowPending extends BorrowState {
  const BorrowPending({
    required this.transactionId,
    required super.activeLoanCount,
    required this.idempotencyKey,
    super.activeBookIds = const {},
  });

  final String transactionId;
  final String idempotencyKey;
}

final class BorrowCompleted extends BorrowState {
  const BorrowCompleted({
    required super.activeLoanCount,
    super.activeBookIds = const {},
  });
}

final class BorrowFailed extends BorrowState {
  const BorrowFailed({
    required this.errorMessage,
    required this.idempotencyKey,
    required super.activeLoanCount,
    super.activeBookIds = const {},
  });

  final String errorMessage;
  final String idempotencyKey;
}

class BorrowCubit extends Cubit<BorrowState> {
  BorrowCubit({
    required TransactionRepository transactionRepository,
    required DashboardRefreshNotifier dashboardRefreshNotifier,
  })  : _transactionRepository = transactionRepository,
         _dashboardRefreshNotifier = dashboardRefreshNotifier,
        super(const BorrowIdle());

  final TransactionRepository _transactionRepository;
  final DashboardRefreshNotifier _dashboardRefreshNotifier;

  static const _uuid = Uuid();
  static const _pollInterval = Duration(seconds: 3);
  static const _pollTimeout = Duration(seconds: 60);
  static const _poller = AsyncPoller(
    interval: _pollInterval,
    timeout: _pollTimeout,
  );

  bool _isPolling = false;

  @override
  Future<void> close() {
    _cancelPolling();
    return super.close();
  }

  Future<void> loadActiveLoans() async {
    try {
      final loans = await _transactionRepository.getActiveLoans();
      final bookIds = loans.map((l) => l.book.id).toSet();
      emit(BorrowIdle(
        activeLoanCount: loans.length,
        activeLoanCountLoaded: true,
        activeLoanCountLoadFailed: false,
        activeBookIds: bookIds,
      ));
    } catch (_) {
      emit(const BorrowIdle(
        activeLoanCount: 0,
        activeLoanCountLoaded: false,
        activeLoanCountLoadFailed: true,
        activeBookIds: {},
      ));
    }
  }

  Future<void> borrow({required Book book}) async {
    if (state is BorrowSubmitting || state is BorrowPending) {
      return;
    }

    final activeCount = _activeLoanCount;
    final activeBookIds = state.activeBookIds;

    if (activeCount >= 3) {
      emit(BorrowFailed(
        errorMessage: 'Sudah mencapai maksimal 3 buku',
        idempotencyKey: '',
        activeLoanCount: activeCount,
        activeBookIds: activeBookIds,
      ));
      return;
    }

    if (book.stock <= 0) {
      emit(BorrowFailed(
        errorMessage: 'Stok buku habis',
        idempotencyKey: '',
        activeLoanCount: activeCount,
        activeBookIds: activeBookIds,
      ));
      return;
    }

    final idempotencyKey = _extractIdempotencyKey() ?? _uuid.v4();

    emit(BorrowSubmitting(
      activeLoanCount: activeCount,
      idempotencyKey: idempotencyKey,
      activeBookIds: activeBookIds,
    ));

    try {
      final loan = await _transactionRepository.borrowBook(
        bookId: book.id,
        idempotencyKey: idempotencyKey,
      );

      if (loan.status == TransactionStatus.pending) {
        emit(BorrowPending(
          transactionId: loan.id,
          activeLoanCount: activeCount,
          idempotencyKey: idempotencyKey,
          activeBookIds: activeBookIds,
        ));
        unawaited(_startPolling(loan.id));
      } else if (loan.status == TransactionStatus.active) {
        emit(BorrowCompleted(
          activeLoanCount: activeCount + 1,
          activeBookIds: {...activeBookIds, book.id},
        ));
        _dashboardRefreshNotifier.notifyBorrowCompleted();
      } else {
        emit(BorrowFailed(
          errorMessage: 'Status tidak dikenal: ${loan.status.name}',
          idempotencyKey: idempotencyKey,
          activeLoanCount: activeCount,
          activeBookIds: activeBookIds,
        ));
      }
    } on AppException catch (e) {
      emit(BorrowFailed(
        errorMessage: e.message,
        idempotencyKey: idempotencyKey,
        activeLoanCount: activeCount,
        activeBookIds: activeBookIds,
      ));
    } catch (e) {
      emit(BorrowFailed(
        errorMessage: 'Terjadi kesalahan yang tidak diketahui',
        idempotencyKey: idempotencyKey,
        activeLoanCount: activeCount,
        activeBookIds: activeBookIds,
      ));
    }
  }

  void reset() {
    _cancelPolling();
    emit(const BorrowIdle());
  }

  String? _extractIdempotencyKey() {
    return switch (state) {
      BorrowSubmitting s => s.idempotencyKey,
      BorrowPending s => s.idempotencyKey,
      BorrowFailed s => s.idempotencyKey,
      _ => null,
    };
  }

  int get _activeLoanCount {
    return switch (state) {
      BorrowIdle s => s.activeLoanCount,
      BorrowSubmitting s => s.activeLoanCount,
      BorrowPending s => s.activeLoanCount,
      BorrowCompleted s => s.activeLoanCount,
      BorrowFailed s => s.activeLoanCount,
    };
  }

  Future<void> _startPolling(String transactionId) async {
    _isPolling = true;
    final idempotencyKey = _extractIdempotencyKey() ?? '';
    final activeCount = _activeLoanCount;

    await _poller.run(
      shouldContinue: () => _isPolling && state is BorrowPending,
      onTimeout: () async {
        _cancelPolling();
        emit(BorrowFailed(
          errorMessage:
              'Transaksi masih diproses. Silakan periksa kembali nanti.',
          idempotencyKey: idempotencyKey,
          activeLoanCount: activeCount,
          activeBookIds: state.activeBookIds,
        ));
      },
      onTick: () async {
        try {
          final loan = await _transactionRepository.getTransactionById(
            transactionId,
          );
          if (!_isPolling || state is! BorrowPending) {
            return;
          }

          if (loan.status == TransactionStatus.active) {
            _cancelPolling();
            emit(BorrowCompleted(
              activeLoanCount: _activeLoanCount + 1,
              activeBookIds: {...state.activeBookIds, loan.book.id},
            ));
            _dashboardRefreshNotifier.notifyBorrowCompleted();
          } else if (loan.status == TransactionStatus.cancelled) {
            _cancelPolling();
            emit(BorrowFailed(
              errorMessage: 'Peminjaman dibatalkan oleh sistem.',
              idempotencyKey: idempotencyKey,
              activeLoanCount: activeCount,
              activeBookIds: state.activeBookIds,
            ));
          }
        } catch (_) {
          // Continue polling on error (transient network issues)
        }
      },
    );
  }

  void _cancelPolling() {
    _isPolling = false;
  }
}
