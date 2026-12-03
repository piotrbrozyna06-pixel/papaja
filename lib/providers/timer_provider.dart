import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum StationTimerStatus {
  ready,
  awaitingStart,
  counting,
  awaitingCancel,
  completed,
}

class StationTimer {
  const StationTimer({
    required this.id,
    required this.name,
    required this.status,
    required this.remainingSeconds,
  });

  final String id;
  final String name;
  final StationTimerStatus status;
  final int remainingSeconds;

  StationTimer copyWith({StationTimerStatus? status, int? remainingSeconds}) {
    return StationTimer(
      id: id,
      name: name,
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
    );
  }
}

final stationTimersProvider =
    NotifierProvider<StationTimersController, Map<String, StationTimer>>(
      StationTimersController.new,
    );

class StationTimersController extends Notifier<Map<String, StationTimer>> {
  static const duration = Duration(seconds: 10);
  static const confirmationTimeout = Duration(seconds: 3);
  Timer? _ticker;
  final Map<String, Timer> _confirmationTimers = {};

  @override
  Map<String, StationTimer> build() {
    ref.onDispose(() {
      _ticker?.cancel();
      for (final timer in _confirmationTimers.values) {
        timer.cancel();
      }
      _confirmationTimers.clear();
    });

    final timers = <String, StationTimer>{};
    for (var index = 1; index <= 5; index++) {
      final meatId = 'meat_$index';
      final stickerId = 'sticker_$index';
      timers[meatId] = StationTimer(
        id: meatId,
        name: 'Mięso $index',
        status: StationTimerStatus.ready,
        remainingSeconds: duration.inSeconds,
      );
      timers[stickerId] = StationTimer(
        id: stickerId,
        name: 'Naklejka $index',
        status: StationTimerStatus.ready,
        remainingSeconds: duration.inSeconds,
      );
    }
    return timers;
  }

  void tap(String id) {
    final timer = state[id];
    if (timer == null) return;

    switch (timer.status) {
      case StationTimerStatus.ready:
        _setTimer(timer.copyWith(status: StationTimerStatus.awaitingStart));
      case StationTimerStatus.awaitingStart:
        _start(timer);
      case StationTimerStatus.counting:
        _setTimer(timer.copyWith(status: StationTimerStatus.awaitingCancel));
        _scheduleCancelConfirmationTimeout(id);
      case StationTimerStatus.awaitingCancel:
        _cancel(timer);
      case StationTimerStatus.completed:
        return;
    }
  }

  void _start(StationTimer timer) {
    _cancelConfirmationTimers(timer.id);
    _setTimer(
      timer.copyWith(
        status: StationTimerStatus.counting,
        remainingSeconds: duration.inSeconds,
      ),
    );
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _cancel(StationTimer timer) {
    _cancelConfirmationTimers(timer.id);
    _setTimer(
      timer.copyWith(
        status: StationTimerStatus.ready,
        remainingSeconds: duration.inSeconds,
      ),
    );
    _stopTickerWhenIdle();
  }

  void _setTimer(StationTimer timer) {
    state = {...state, timer.id: timer};
  }

  void _scheduleCancelConfirmationTimeout(String id) {
    _cancelConfirmationTimers(id);
    _confirmationTimers[id] = Timer(confirmationTimeout, () {
      _confirmationTimers.remove(id);
      final timer = state[id];
      if (timer == null || timer.status != StationTimerStatus.awaitingCancel) {
        return;
      }
      _setTimer(timer.copyWith(status: StationTimerStatus.counting));
    });
  }

  void _cancelConfirmationTimers(String id) {
    _confirmationTimers.remove(id)?.cancel();
  }

  void _tick() {
    var hasRunningTimer = false;
    final updated = <String, StationTimer>{};

    for (final entry in state.entries) {
      final timer = entry.value;
      if (timer.status != StationTimerStatus.counting &&
          timer.status != StationTimerStatus.awaitingCancel) {
        updated[entry.key] = timer;
        continue;
      }

      if (timer.remainingSeconds <= 1) {
        _cancelConfirmationTimers(timer.id);
        updated[entry.key] = timer.copyWith(
          status: StationTimerStatus.completed,
          remainingSeconds: 0,
        );
      } else {
        hasRunningTimer = true;
        updated[entry.key] = timer.copyWith(
          remainingSeconds: timer.remainingSeconds - 1,
        );
      }
    }

    state = updated;
    if (!hasRunningTimer) _ticker?.cancel();
    if (!hasRunningTimer) _ticker = null;
  }

  void _stopTickerWhenIdle() {
    final hasRunningTimer = state.values.any(
      (timer) =>
          timer.status == StationTimerStatus.counting ||
          timer.status == StationTimerStatus.awaitingCancel,
    );
    if (!hasRunningTimer) {
      _ticker?.cancel();
      _ticker = null;
    }
  }
}
