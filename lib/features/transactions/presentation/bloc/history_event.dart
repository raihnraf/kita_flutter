part of 'history_bloc.dart';

sealed class HistoryEvent {
  const HistoryEvent();
}

final class HistoryRequested extends HistoryEvent {
  const HistoryRequested();
}
