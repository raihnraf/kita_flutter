import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

typedef RefreshCallback = void Function();

enum ReturnStatus { idle, submitting, pendingRemote, completed, failed }

class ReturnState {
  const ReturnState({
    this.returningLoanId,
    this.status = ReturnStatus.idle,
    this.errorMessage,
  });

  final String? returningLoanId;
  final ReturnStatus status;
  final String? errorMessage;

  ReturnState copyWith({
    String? returningLoanId,
    ReturnStatus? status,
    String? errorMessage,
    bool clearError = false,
    bool clearLoanId = false,
  }) {
    return ReturnState(
      returningLoanId:
          clearLoanId ? null : (returningLoanId ?? this.returningLoanId),
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ReturnCubit extends Cubit<ReturnState> {
  ReturnCubit({
    required TransactionRepository transactionRepository,
    required DashboardRefreshNotifier dashboardRefreshNotifier,
    required RefreshCallback onCompleted,
  })  : _transactionRepository = transactionRepository,
        _dashboardRefreshNotifier = dashboardRefreshNotifier,
        _onCompleted = onCompleted,
        super(const ReturnState());

  final TransactionRepository _transactionRepository;
  final DashboardRefreshNotifier _dashboardRefreshNotifier;
  final RefreshCallback _onCompleted;

  static const _uuid = Uuid();
  static const _pollInterval = Duration(seconds: 3);
  static const _pollTimeout = Duration(seconds: 60);

  bool _isPolling = false;

  @override
  Future<void> close() {
    _cancelPolling();
    return super.close();
  }

  Future<void> returnBook(String loanId) async {
    if (state.status == ReturnStatus.submitting ||
        state.status == ReturnStatus.pendingRemote) {
      return;
    }

    final idempotencyKey = _uuid.v4();

    emit(state.copyWith(
      returningLoanId: loanId,
      status: ReturnStatus.submitting,
    ));

    try {
      final loan = await _transactionRepository.returnBook(
        transactionId: loanId,
        idempotencyKey: idempotencyKey,
      );

      if (loan.status == TransactionStatus.returnPending) {
        emit(state.copyWith(
          returningLoanId: loanId,
          status: ReturnStatus.pendingRemote,
        ));
        unawaited(_startPolling(loanId));
      } else if (loan.status == TransactionStatus.returned ||
          loan.status == TransactionStatus.returnedLate) {
        _dashboardRefreshNotifier.notifyReturnCompleted();
        _onCompleted();
      } else {
        emit(state.copyWith(
          returningLoanId: loanId,
          status: ReturnStatus.failed,
          errorMessage: 'Status tidak dikenal: ${loan.status.name}',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        returningLoanId: loanId,
        status: ReturnStatus.failed,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _startPolling(String loanId) async {
    _isPolling = true;
    final start = DateTime.now();

    while (_isPolling && state.status == ReturnStatus.pendingRemote) {
      if (DateTime.now().difference(start) > _pollTimeout) {
        emit(state.copyWith(
          returningLoanId: loanId,
          status: ReturnStatus.failed,
          errorMessage:
              'Pengembalian masih diproses. Silakan periksa kembali nanti.',
        ));
        break;
      }

      await Future.delayed(_pollInterval);
      if (!_isPolling || state.status != ReturnStatus.pendingRemote) break;

      try {
        final txn = await _transactionRepository.getTransactionById(loanId);
        if (!_isPolling || state.status != ReturnStatus.pendingRemote) break;

        if (txn.status == TransactionStatus.returned ||
            txn.status == TransactionStatus.returnedLate) {
          _isPolling = false;
          _dashboardRefreshNotifier.notifyReturnCompleted();
          _onCompleted();
          break;
        } else if (txn.status == TransactionStatus.active) {
          _isPolling = false;
          emit(state.copyWith(
            returningLoanId: loanId,
            status: ReturnStatus.failed,
            errorMessage: 'Pengembalian gagal. Silakan coba lagi.',
          ));
          break;
        }
      } catch (_) {
        // Continue polling on transient errors
      }
    }
  }

  void _cancelPolling() {
    _isPolling = false;
  }
}
