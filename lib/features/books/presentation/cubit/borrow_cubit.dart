import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../../../features/transactions/domain/models/transaction.dart';
import '../../../../features/transactions/domain/repositories/transaction_repository.dart';
import '../../domain/models/book.dart';

enum BorrowStatus { idle, submitting, pendingRemote, completed, failed }

class BorrowState {
  const BorrowState({
    this.status = BorrowStatus.idle,
    this.errorMessage,
    this.transactionId,
    this.activeLoanCount = 0,
  });

  final BorrowStatus status;
  final String? errorMessage;
  final String? transactionId;
  final int activeLoanCount;

  BorrowState copyWith({
    BorrowStatus? status,
    String? errorMessage,
    String? transactionId,
    int? activeLoanCount,
    bool clearError = false,
    bool clearTransactionId = false,
  }) {
    return BorrowState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      transactionId: clearTransactionId
          ? null
          : (transactionId ?? this.transactionId),
      activeLoanCount: activeLoanCount ?? this.activeLoanCount,
    );
  }
}

class BorrowCubit extends Cubit<BorrowState> {
  BorrowCubit({
    required TransactionRepository transactionRepository,
    required DashboardRefreshNotifier dashboardRefreshNotifier,
  })  : _transactionRepository = transactionRepository,
        _dashboardRefreshNotifier = dashboardRefreshNotifier,
        super(const BorrowState());

  final TransactionRepository _transactionRepository;
  final DashboardRefreshNotifier _dashboardRefreshNotifier;

  static const _uuid = Uuid();
  static const _pollInterval = Duration(seconds: 3);
  static const _pollTimeout = Duration(seconds: 60);

  bool _isPolling = false;

  @override
  Future<void> close() {
    _cancelPolling();
    return super.close();
  }

  Future<void> loadActiveLoans() async {
    try {
      final loans = await _transactionRepository.getActiveLoans();
      emit(state.copyWith(activeLoanCount: loans.length));
    } catch (_) {}
  }

  Future<void> borrow({required Book book, required int activeLoanCount}) async {
    if (state.status == BorrowStatus.submitting ||
        state.status == BorrowStatus.pendingRemote) {
      return;
    }

    final idempotencyKey = _uuid.v4();

    emit(state.copyWith(
      status: BorrowStatus.submitting,
      activeLoanCount: activeLoanCount,
    ));

    try {
      final loan = await _transactionRepository.borrowBook(
        bookId: book.id,
        idempotencyKey: idempotencyKey,
      );

      if (loan.status == TransactionStatus.pending) {
        emit(state.copyWith(
          status: BorrowStatus.pendingRemote,
          transactionId: loan.id,
        ));
        unawaited(_startPolling(loan.id));
      } else if (loan.status == TransactionStatus.active) {
        emit(state.copyWith(
          status: BorrowStatus.completed,
          activeLoanCount: activeLoanCount + 1,
        ));
        _dashboardRefreshNotifier.notifyBorrowCompleted();
      } else {
        emit(state.copyWith(
          status: BorrowStatus.failed,
          errorMessage: 'Status tidak dikenal: ${loan.status.name}',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: BorrowStatus.failed,
        errorMessage: e.toString(),
      ));
    }
  }

  void reset() {
    _cancelPolling();
    emit(const BorrowState());
  }

  Future<void> _startPolling(String transactionId) async {
    _isPolling = true;
    final start = DateTime.now();

    while (_isPolling && state.status == BorrowStatus.pendingRemote) {
      if (DateTime.now().difference(start) > _pollTimeout) {
        emit(state.copyWith(
          status: BorrowStatus.failed,
          errorMessage:
              'Transaksi masih diproses. Silakan periksa kembali nanti.',
        ));
        break;
      }

      await Future.delayed(_pollInterval);
      if (!_isPolling || state.status != BorrowStatus.pendingRemote) break;

      try {
        final loan = await _transactionRepository.getTransactionById(transactionId);
        if (!_isPolling || state.status != BorrowStatus.pendingRemote) break;

        if (loan.status == TransactionStatus.active) {
          _isPolling = false;
          emit(state.copyWith(
            status: BorrowStatus.completed,
            activeLoanCount: state.activeLoanCount + 1,
          ));
          _dashboardRefreshNotifier.notifyBorrowCompleted();
          break;
        } else if (loan.status == TransactionStatus.cancelled) {
          _isPolling = false;
          emit(state.copyWith(
            status: BorrowStatus.failed,
            errorMessage: 'Peminjaman dibatalkan oleh sistem.',
          ));
          break;
        }
      } catch (_) {
        // Continue polling on error (transient network issues)
      }
    }
  }

  void _cancelPolling() {
    _isPolling = false;
  }
}
