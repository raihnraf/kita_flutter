import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

part 'history_event.dart';
part 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc({required TransactionRepository transactionRepository})
      : _transactionRepository = transactionRepository,
        super(const HistoryInitial()) {
    on<HistoryRequested>(_onRequested);
    on<HistoryNextPageRequested>(_onNextPageRequested);
  }

  final TransactionRepository _transactionRepository;

  Future<void> _onRequested(
    HistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistoryLoading());
    try {
      final transactions = await _transactionRepository.getHistory(page: 1, perPage: 20);
      emit(HistoryReady(
        transactions: transactions,
        page: 1,
        hasReachedMax: transactions.length < 20,
        isLoadMoreRunning: false,
      ));
    } on AppException catch (e) {
      emit(HistoryError(message: e.message));
    } catch (e) {
      emit(const HistoryError(message: 'Terjadi kesalahan yang tidak diketahui'));
    }
  }

  Future<void> _onNextPageRequested(
    HistoryNextPageRequested event,
    Emitter<HistoryState> emit,
  ) async {
    final current = state;
    if (current is! HistoryReady) return;
    if (current.hasReachedMax || current.isLoadMoreRunning) return;

    emit(current.copyWith(isLoadMoreRunning: true));

    try {
      final nextPage = current.page + 1;
      final transactions = await _transactionRepository.getHistory(page: nextPage, perPage: 20);

      emit(HistoryReady(
        transactions: List<HistoryTransaction>.from(current.transactions)..addAll(transactions),
        page: nextPage,
        hasReachedMax: transactions.length < 20,
        isLoadMoreRunning: false,
      ));
    } catch (_) {
      emit(current.copyWith(isLoadMoreRunning: false));
    }
  }
}
