part of 'active_loans_bloc.dart';

sealed class ActiveLoansState {
  const ActiveLoansState();
}

final class ActiveLoansInitial extends ActiveLoansState {
  const ActiveLoansInitial();
}

final class ActiveLoansLoading extends ActiveLoansState {
  const ActiveLoansLoading();
}

final class ActiveLoansReady extends ActiveLoansState {
  const ActiveLoansReady({required this.loans});

  final List<Loan> loans;
}

final class ActiveLoansError extends ActiveLoansState {
  const ActiveLoansError({required this.message});

  final String message;
}
