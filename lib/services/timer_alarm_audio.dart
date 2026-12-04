import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

abstract interface class TimerAlarmAudio {
  Future<void> playLoop(String assetPath);
  Future<void> stop();
  Future<void> dispose();
}

class JustAudioTimerAlarm implements TimerAlarmAudio {
  JustAudioTimerAlarm({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> playLoop(String assetPath) async {
    await _player.setAsset(assetPath);
    await _player.setLoopMode(LoopMode.one);
    await _player.play();
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

typedef TimerAlarmAudioFactory = TimerAlarmAudio Function(String timerId);

final timerAlarmAudioFactoryProvider = Provider<TimerAlarmAudioFactory>(
  (ref) =>
      (_) => JustAudioTimerAlarm(),
);
