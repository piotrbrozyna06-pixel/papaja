import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papaja/services/notification_service.dart';
import 'package:papaja/services/timer_alarm_audio.dart';
import 'package:papaja/providers/timer_alarm_sound_provider.dart';

class MeatTimerConfig {
  const MeatTimerConfig({
    required this.id,
    required this.name,
    required this.imageAsset,
    required this.duration,
  });

  final String id;
  final String name;
  final String? imageAsset;
  final Duration duration;
}

const meatTimerConfigs = [
  MeatTimerConfig(
    id: 'nuggets',
    name: 'Nuggets',
    imageAsset: 'assets/images/nuggets.jpeg',
    duration: Duration(minutes: 3, seconds: 45),
  ),
  MeatTimerConfig(
    id: 'tenders',
    name: 'Tenders',
    imageAsset: 'assets/images/tenders.jpeg',
    duration: Duration(minutes: 3, seconds: 15),
  ),
  MeatTimerConfig(
    id: 'fillet',
    name: 'Fillet',
    imageAsset: 'assets/images/filet.jpeg',
    duration: Duration(minutes: 6),
  ),
  MeatTimerConfig(
    id: 'wings',
    name: 'Wings',
    imageAsset: 'assets/images/wings.jpeg',
    duration: Duration(minutes: 7),
  ),
  MeatTimerConfig(
    id: 'ten_seconds',
    name: '10 sekund',
    imageAsset: null,
    duration: Duration(seconds: 10),
  ),
];

enum MeatTimerStatus { idle, confirmStart, running, confirmCancel, done }

class MeatTimerState {
  const MeatTimerState({required this.status, required this.remainingSeconds});

  final MeatTimerStatus status;
  final int remainingSeconds;
}

final meatTimerProvider =
    NotifierProvider.family<
      MeatTimerController,
      MeatTimerState,
      MeatTimerConfig
    >((config) => MeatTimerController(config));

class MeatTimerController extends Notifier<MeatTimerState> {
  MeatTimerController(this.config);

  static const confirmationTimeout = Duration(seconds: 20);

  final MeatTimerConfig config;
  Timer? _countdown;
  Timer? _confirmation;
  late final TimerAlarmAudio _alarmAudio;
  int _alarmGeneration = 0;
  bool _disposed = false;

  @override
  MeatTimerState build() {
    _alarmAudio = ref.read(timerAlarmAudioFactoryProvider)(config.id);
    ref.onDispose(() {
      _disposed = true;
      _alarmGeneration++;
      _countdown?.cancel();
      _confirmation?.cancel();
      unawaited(_disposeAlarmAudio());
    });
    return MeatTimerState(
      status: MeatTimerStatus.idle,
      remainingSeconds: config.duration.inSeconds,
    );
  }

  void tap() {
    switch (state.status) {
      case MeatTimerStatus.idle:
        state = MeatTimerState(
          status: MeatTimerStatus.confirmStart,
          remainingSeconds: config.duration.inSeconds,
        );
        _scheduleConfirmationTimeout(MeatTimerStatus.confirmStart);
      case MeatTimerStatus.confirmStart:
        _cancelConfirmation();
        state = MeatTimerState(
          status: MeatTimerStatus.running,
          remainingSeconds: config.duration.inSeconds,
        );
        _startCountdown();
      case MeatTimerStatus.running:
        state = MeatTimerState(
          status: MeatTimerStatus.confirmCancel,
          remainingSeconds: state.remainingSeconds,
        );
        _scheduleConfirmationTimeout(MeatTimerStatus.confirmCancel);
      case MeatTimerStatus.confirmCancel:
        _reset();
      case MeatTimerStatus.done:
        _reset();
    }
  }

  void _scheduleConfirmationTimeout(MeatTimerStatus status) {
    _cancelConfirmation();
    _confirmation = Timer(confirmationTimeout, () {
      _confirmation = null;
      if (state.status != status) return;

      if (status == MeatTimerStatus.confirmStart) {
        _reset();
      } else {
        state = MeatTimerState(
          status: MeatTimerStatus.running,
          remainingSeconds: state.remainingSeconds,
        );
      }
    });
  }

  void _startCountdown() {
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.remainingSeconds <= 1) {
        _countdown?.cancel();
        _countdown = null;
        state = const MeatTimerState(
          status: MeatTimerStatus.done,
          remainingSeconds: 0,
        );
        _startAlarm();
        unawaited(
          ref.read(notificationServiceProvider).showTimerCompleted(config.name),
        );
        return;
      }

      state = MeatTimerState(
        status: state.status,
        remainingSeconds: state.remainingSeconds - 1,
      );
    });
  }

  void _cancelConfirmation() {
    _confirmation?.cancel();
    _confirmation = null;
  }

  void _reset() {
    _cancelConfirmation();
    _countdown?.cancel();
    _countdown = null;
    _stopAlarm();
    state = MeatTimerState(
      status: MeatTimerStatus.idle,
      remainingSeconds: config.duration.inSeconds,
    );
  }

  void _startAlarm() {
    final generation = ++_alarmGeneration;
    unawaited(_playAlarm(generation));
  }

  Future<void> _playAlarm(int generation) async {
    try {
      final sound = await ref.read(timerAlarmSoundProvider.future);
      if (_disposed ||
          generation != _alarmGeneration ||
          state.status != MeatTimerStatus.done) {
        return;
      }
      await _alarmAudio.playLoop(sound.assetPath);
      if (_disposed) return;
      if (generation != _alarmGeneration ||
          state.status != MeatTimerStatus.done) {
        await _alarmAudio.stop();
      }
    } catch (error, stackTrace) {
      _reportAlarmError(error, stackTrace, 'play');
    }
  }

  void _stopAlarm() {
    _alarmGeneration++;
    unawaited(_stopAlarmSafely());
  }

  Future<void> _stopAlarmSafely() async {
    try {
      await _alarmAudio.stop();
    } catch (error, stackTrace) {
      _reportAlarmError(error, stackTrace, 'stop');
    }
  }

  Future<void> _disposeAlarmAudio() async {
    try {
      await _alarmAudio.dispose();
    } catch (error, stackTrace) {
      _reportAlarmError(error, stackTrace, 'dispose');
    }
  }

  void _reportAlarmError(Object error, StackTrace stackTrace, String action) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'Papaja meat timers',
        context: ErrorDescription('while trying to $action a timer alarm'),
      ),
    );
  }
}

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
      final stickerId = 'sticker_$index';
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
