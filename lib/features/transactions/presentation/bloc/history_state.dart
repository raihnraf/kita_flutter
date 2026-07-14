part of 'history_bloc.dart';

sealed class HistoryState {
  const HistoryState();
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
}

final class HistoryError extends HistoryState {
  const HistoryError({required this.message});

  final String message;
}
