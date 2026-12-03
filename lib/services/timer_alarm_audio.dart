import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class TimerAlarmAudio {
  Future<void> playLoop();
  Future<void> stop();
  Future<void> dispose();
}

class AudioPlayersTimerAlarm implements TimerAlarmAudio {
  AudioPlayersTimerAlarm({AudioPlayer? player})
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Future<void> playLoop() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.play(AssetSource('audio/alarm.mp3'), volume: 1);
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

typedef TimerAlarmAudioFactory = TimerAlarmAudio Function(String timerId);

final timerAlarmAudioFactoryProvider = Provider<TimerAlarmAudioFactory>(
  (ref) =>
      (_) => AudioPlayersTimerAlarm(),
);
