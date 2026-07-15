import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/utils/async_poller.dart';
import '../../../../core/utils/dashboard_refresh_notifier.dart';
import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

typedef RefreshCallback = void Function();

sealed class ReturnState {
  const ReturnState();
}

final class ReturnIdle extends ReturnState {
  const ReturnIdle();
}

final class ReturnSubmitting extends ReturnState {
  const ReturnSubmitting({required this.loanId, required this.idempotencyKey});

  final String loanId;
  final String idempotencyKey;
}

final class ReturnPending extends ReturnState {
  const ReturnPending({required this.loanId, required this.idempotencyKey});

  final String loanId;
  final String idempotencyKey;
}

final class ReturnCompleted extends ReturnState {
  const ReturnCompleted();
}

final class ReturnFailed extends ReturnState {
  const ReturnFailed({
    required this.loanId,
    required this.errorMessage,
    required this.idempotencyKey,
  });

  final String loanId;
  final String errorMessage;
  final String idempotencyKey;
}

class ReturnCubit extends Cubit<ReturnState> {
  ReturnCubit({
    required TransactionRepository transactionRepository,
    required DashboardRefreshNotifier dashboardRefreshNotifier,
    required RefreshCallback onCompleted,
  })  : _transactionRepository = transactionRepository,
        _dashboardRefreshNotifier = dashboardRefreshNotifier,
        _onCompleted = onCompleted,
        super(const ReturnIdle());

  final TransactionRepository _transactionRepository;
  final DashboardRefreshNotifier _dashboardRefreshNotifier;
  final RefreshCallback _onCompleted;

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

  Future<void> returnBook(String loanId) async {
    if (state is ReturnSubmitting || state is ReturnPending) {
      return;
    }

    final idempotencyKey = _extractIdempotencyKey() ?? _uuid.v4();

    emit(ReturnSubmitting(loanId: loanId, idempotencyKey: idempotencyKey));

    try {
      final loan = await _transactionRepository.returnBook(
        transactionId: loanId,
        idempotencyKey: idempotencyKey,
      );

      if (loan.status == TransactionStatus.returnPending) {
        emit(ReturnPending(loanId: loanId, idempotencyKey: idempotencyKey));
        unawaited(_startPolling(loanId));
      } else if (loan.status == TransactionStatus.returned ||
          loan.status == TransactionStatus.returnedLate) {
        emit(const ReturnCompleted());
        _dashboardRefreshNotifier.notifyReturnCompleted();
        _onCompleted();
      } else {
        emit(ReturnFailed(
          loanId: loanId,
          errorMessage: 'Status tidak dikenal: ${loan.status.name}',
          idempotencyKey: idempotencyKey,
        ));
      }
    } on AppException catch (e) {
      emit(ReturnFailed(loanId: loanId, errorMessage: e.message, idempotencyKey: idempotencyKey));
    } catch (e) {
      emit(ReturnFailed(
        loanId: loanId,
        errorMessage: 'Terjadi kesalahan yang tidak diketahui',
        idempotencyKey: idempotencyKey,
      ));
    }
  }

  String? _extractIdempotencyKey() {
    return switch (state) {
      ReturnSubmitting s => s.idempotencyKey,
      ReturnPending s => s.idempotencyKey,
      ReturnFailed s => s.idempotencyKey,
      _ => null,
    };
  }

  Future<void> _startPolling(String loanId) async {
    _isPolling = true;
    final idempotencyKey = _extractIdempotencyKey() ?? '';

    await _poller.run(
      shouldContinue: () => _isPolling && state is ReturnPending,
      onTimeout: () async {
        _cancelPolling();
        emit(ReturnFailed(
          loanId: loanId,
          errorMessage:
              'Pengembalian masih diproses. Silakan periksa kembali nanti.',
          idempotencyKey: idempotencyKey,
        ));
      },
      onTick: () async {
        try {
          final txn = await _transactionRepository.getTransactionById(loanId);
          if (!_isPolling || state is! ReturnPending) {
            return;
          }

          if (txn.status == TransactionStatus.returned ||
              txn.status == TransactionStatus.returnedLate) {
            _cancelPolling();
            emit(const ReturnCompleted());
            _dashboardRefreshNotifier.notifyReturnCompleted();
            _onCompleted();
          } else if (txn.status == TransactionStatus.active) {
            _cancelPolling();
            emit(ReturnFailed(
              loanId: loanId,
              errorMessage: 'Pengembalian gagal. Silakan coba lagi.',
              idempotencyKey: idempotencyKey,
            ));
          }
        } catch (_) {
          // Continue polling on transient errors
        }
      },
    );
  }

  void _cancelPolling() {
    _isPolling = false;
  }

  void reset() {
    _cancelPolling();
    emit(const ReturnIdle());
  }
}
