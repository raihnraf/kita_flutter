import 'dart:async';

typedef AsyncPollPredicate = bool Function();
typedef AsyncPollAction = Future<void> Function();

class AsyncPoller {
  const AsyncPoller({
    required this.interval,
    required this.timeout,
  });

  final Duration interval;
  final Duration timeout;

  Future<void> run({
    required AsyncPollPredicate shouldContinue,
    required AsyncPollAction onTimeout,
    required AsyncPollAction onTick,
  }) async {
    final start = DateTime.now();

    while (shouldContinue()) {
      if (DateTime.now().difference(start) > timeout) {
        await onTimeout();
        break;
      }

      await Future.delayed(interval);
      if (!shouldContinue()) {
        break;
      }

      await onTick();
    }
  }
}
