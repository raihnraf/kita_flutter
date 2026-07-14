part of 'active_loans_bloc.dart';

sealed class ActiveLoansEvent {
  const ActiveLoansEvent();
}

final class ActiveLoansRequested extends ActiveLoansEvent {
  const ActiveLoansRequested();
}
