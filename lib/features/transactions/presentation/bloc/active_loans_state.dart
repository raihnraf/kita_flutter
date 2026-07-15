part of 'active_loans_bloc.dart';

sealed class ActiveLoansState extends Equatable {
  const ActiveLoansState();

  @override
  List<Object?> get props => [];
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

  @override
  List<Object?> get props => [loans];
}

final class ActiveLoansError extends ActiveLoansState {
  const ActiveLoansError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
