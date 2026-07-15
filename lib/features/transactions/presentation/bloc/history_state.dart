part of 'history_bloc.dart';

sealed class HistoryState extends Equatable {
  const HistoryState();

  @override
  List<Object?> get props => [];
}

final class HistoryInitial extends HistoryState {
  const HistoryInitial();
}

final class HistoryLoading extends HistoryState {
  const HistoryLoading();
}

final class HistoryReady extends HistoryState {
  const HistoryReady({required this.transactions});

  final List<HistoryTransaction> transactions;

  @override
  List<Object?> get props => [transactions];
}

final class HistoryError extends HistoryState {
  const HistoryError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
