import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

part 'history_event.dart';
part 'history_state.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  HistoryBloc({required TransactionRepository transactionRepository})
      : _transactionRepository = transactionRepository,
        super(const HistoryInitial()) {
    on<HistoryRequested>(_onRequested);
  }

  final TransactionRepository _transactionRepository;

  Future<void> _onRequested(
    HistoryRequested event,
    Emitter<HistoryState> emit,
  ) async {
    emit(const HistoryLoading());
    try {
      final transactions = await _transactionRepository.getHistory();
      emit(HistoryReady(transactions: transactions));
    } catch (e) {
      emit(HistoryError(message: e.toString()));
    }
  }
}
