import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

enum StationTimerStatus { ready, counting, completed }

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
  Timer? _ticker;

  @override
  Map<String, StationTimer> build() {
    ref.onDispose(() => _ticker?.cancel());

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

  void start(String id) {
    final timer = state[id];
    if (timer == null || timer.status != StationTimerStatus.ready) return;

    state = {
      ...state,
      id: timer.copyWith(
        status: StationTimerStatus.counting,
        remainingSeconds: duration.inSeconds,
      ),
    };
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void cancel(String id) {
    final timer = state[id];
    if (timer == null || timer.status != StationTimerStatus.counting) return;

    state = {
      ...state,
      id: timer.copyWith(
        status: StationTimerStatus.ready,
        remainingSeconds: duration.inSeconds,
      ),
    };
    _stopTickerWhenIdle();
  }

  void _tick() {
    var hasRunningTimer = false;
    final updated = <String, StationTimer>{};

    for (final entry in state.entries) {
      final timer = entry.value;
      if (timer.status != StationTimerStatus.counting) {
        updated[entry.key] = timer;
        continue;
      }

      if (timer.remainingSeconds <= 1) {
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
      (timer) => timer.status == StationTimerStatus.counting,
    );
    if (!hasRunningTimer) {
      _ticker?.cancel();
      _ticker = null;
    }
  }
}
