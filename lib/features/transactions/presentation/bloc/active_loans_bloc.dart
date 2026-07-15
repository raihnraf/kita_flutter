import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/app_exception.dart';
import '../../domain/models/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

part 'active_loans_event.dart';
part 'active_loans_state.dart';

class ActiveLoansBloc extends Bloc<ActiveLoansEvent, ActiveLoansState> {
  ActiveLoansBloc({
    required TransactionRepository transactionRepository,
  })  : _transactionRepository = transactionRepository,
        super(const ActiveLoansInitial()) {
    on<ActiveLoansRequested>(_onRequested);
  }

  final TransactionRepository _transactionRepository;

  void refresh() => add(const ActiveLoansRequested());

  Future<void> _onRequested(
    ActiveLoansRequested event,
    Emitter<ActiveLoansState> emit,
  ) async {
    emit(const ActiveLoansLoading());
    try {
      final loans = await _transactionRepository.getActiveLoans();
      emit(ActiveLoansReady(loans: loans));
    } on AppException catch (e) {
      emit(ActiveLoansError(message: e.message));
    } catch (e) {
      emit(const ActiveLoansError(message: 'Terjadi kesalahan yang tidak diketahui'));
    }
  }
}
