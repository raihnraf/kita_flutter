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
  const HistoryReady({
    required this.transactions,
    this.page = 1,
    this.hasReachedMax = false,
    this.isLoadMoreRunning = false,
  });

  final List<HistoryTransaction> transactions;
  final int page;
  final bool hasReachedMax;
  final bool isLoadMoreRunning;

  HistoryReady copyWith({
    List<HistoryTransaction>? transactions,
    int? page,
    bool? hasReachedMax,
    bool? isLoadMoreRunning,
  }) {
    return HistoryReady(
      transactions: transactions ?? this.transactions,
      page: page ?? this.page,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadMoreRunning: isLoadMoreRunning ?? this.isLoadMoreRunning,
    );
  }

  @override
  List<Object?> get props => [transactions, page, hasReachedMax, isLoadMoreRunning];
}

final class HistoryError extends HistoryState {
  const HistoryError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
