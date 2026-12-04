import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TimerAlarmSound {
  const TimerAlarmSound({
    required this.id,
    required this.label,
    required this.assetPath,
  });

  final String id;
  final String label;
  final String assetPath;
}

final timerAlarmSoundsProvider = FutureProvider<List<TimerAlarmSound>>((
  ref,
) async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final alarmFiles =
      manifest
          .listAssets()
          .map((assetPath) {
            final match = RegExp(r'^assets/audio/alarm(\d+)\.mp3$')
                .firstMatch(assetPath);
            if (match == null) return null;
            return (
              number: int.parse(match.group(1)!),
              id: 'alarm${match.group(1)}',
              assetPath: assetPath,
            );
          })
          .whereType<({int number, String id, String assetPath})>()
          .toList()
        ..sort((first, second) => first.number.compareTo(second.number));

  if (alarmFiles.isEmpty) {
    throw StateError('Nie znaleziono plików assets/audio/alarm<number>.mp3.');
  }

  return [
    for (final file in alarmFiles)
      TimerAlarmSound(
        id: file.id,
        label: 'Dźwięk ${file.number}',
        assetPath: file.assetPath,
      ),
  ];
});

const _selectedTimerAlarmSoundKey = 'selected_timer_alarm_sound';

final timerAlarmSoundProvider =
    AsyncNotifierProvider<TimerAlarmSoundNotifier, TimerAlarmSound>(
      TimerAlarmSoundNotifier.new,
    );

class TimerAlarmSoundNotifier extends AsyncNotifier<TimerAlarmSound> {
  @override
  Future<TimerAlarmSound> build() async {
    final sounds = await ref.watch(timerAlarmSoundsProvider.future);
    final preferences = await SharedPreferences.getInstance();
    final selectedId = preferences.getString(_selectedTimerAlarmSoundKey);
    return sounds.firstWhere(
      (sound) => sound.id == selectedId,
      orElse: () => sounds.first,
    );
  }

  Future<void> selectSound(String soundId) async {
    final sounds = await ref.read(timerAlarmSoundsProvider.future);
    final sound = sounds.firstWhere(
      (candidate) => candidate.id == soundId,
      orElse: () => throw ArgumentError.value(soundId, 'soundId'),
    );
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _selectedTimerAlarmSoundKey,
      sound.id,
    );
    if (!saved) {
      throw StateError('Nie udało się zapisać ustawienia dźwięku alarmu.');
    }
    state = AsyncData(sound);
  }
}
