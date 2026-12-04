import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papaja/core/theme/app_colors.dart';
import 'package:papaja/core/theme/theme.dart';
import 'package:papaja/providers/timer_provider.dart';
import 'package:papaja/providers/timer_alarm_sound_provider.dart';
import 'package:papaja/widgets/ambient_background.dart';
import 'package:papaja/widgets/assistant_app_bar.dart';

enum TimerGroup { meat, stickers }

class TimerListScreen extends StatelessWidget {
  const TimerListScreen({super.key, required this.group});

  final TimerGroup group;

  @override
  Widget build(BuildContext context) {
    final isMeat = group == TimerGroup.meat;
    final stickerIds = List.generate(5, (index) => 'sticker_${index + 1}');

    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AssistantAppBar(
          title: isMeat ? 'Timery - Mięso' : 'Timery - Naklejki',
          onBack: () => context.pop(),
          action: isMeat
              ? IconButton(
                  key: const Key('timer-settings-button'),
                  tooltip: 'Ustawienia dźwięku',
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (_) => const _TimerAlarmSettingsDialog(),
                  ),
                  icon: const Icon(Icons.settings),
                )
              : null,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: GridView.builder(
              padding: const EdgeInsets.all(24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1,
              ),
              itemCount: isMeat ? meatTimerConfigs.length : stickerIds.length,
              itemBuilder: (context, index) => isMeat
                  ? _MeatTimerTile(config: meatTimerConfigs[index])
                  : _StationTimerTile(timerId: stickerIds[index]),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimerAlarmSettingsDialog extends ConsumerStatefulWidget {
  const _TimerAlarmSettingsDialog();

  @override
  ConsumerState<_TimerAlarmSettingsDialog> createState() =>
      _TimerAlarmSettingsDialogState();
}

class _TimerAlarmSettingsDialogState
    extends ConsumerState<_TimerAlarmSettingsDialog> {
  String? _selectedSoundId;
  String? _saveError;
  bool _isSaving = false;

  Future<void> _save() async {
    final soundId =
        _selectedSoundId ?? ref.read(timerAlarmSoundProvider).requireValue.id;

    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      await ref.read(timerAlarmSoundProvider.notifier).selectSound(soundId);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveError = 'Nie udało się zapisać ustawienia: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final soundState = ref.watch(timerAlarmSoundProvider);
    return AlertDialog(
      title: const Text('Ustawienia Dzwonka'),
      content: SizedBox(
        width: 360,
        child: soundState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Text('Nie udało się wczytać ustawień: $error'),
          data: (selectedSound) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedSoundId ?? selectedSound.id,
                decoration: const InputDecoration(labelText: 'Dzwonek timerów'),
                items: [
                  for (final sound
                      in ref.read(timerAlarmSoundsProvider).requireValue)
                    DropdownMenuItem(value: sound.id, child: Text(sound.label)),
                ],
                onChanged: _isSaving
                    ? null
                    : (soundId) => setState(() {
                        _selectedSoundId = soundId;
                        _saveError = null;
                      }),
              ),
              if (_saveError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _saveError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('Anuluj'),
        ),
        FilledButton(
          onPressed: soundState.hasValue && !_isSaving ? _save : null,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Zapisz'),
        ),
      ],
    );
  }
}

class _MeatTimerTile extends ConsumerWidget {
  const _MeatTimerTile({required this.config});

  final MeatTimerConfig config;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(meatTimerProvider(config));
    final isConfirmation =
        timer.status == MeatTimerStatus.confirmStart ||
        timer.status == MeatTimerStatus.confirmCancel;
    final isDone = timer.status == MeatTimerStatus.done;
    final label = switch (timer.status) {
      MeatTimerStatus.idle => null,
      MeatTimerStatus.confirmStart => 'Start?',
      MeatTimerStatus.running => _formatTime(timer.remainingSeconds),
      MeatTimerStatus.confirmCancel => 'Anulować?',
      MeatTimerStatus.done => 'Czas upłynął!',
    };

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: Key('meat-timer-${config.id}'),
        onTap: () => ref.read(meatTimerProvider(config).notifier).tap(),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Ink(
          decoration: BoxDecoration(
            color: isDone ? const Color(0xFFB3261E) : AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: isConfirmation
                  ? const Color(0xFFFF9F43)
                  : isDone
                  ? const Color(0xFFE24B43)
                  : AppColors.surfaceBorder,
              width: isConfirmation ? 3 : 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (!isDone)
                  if (config.imageAsset case final imageAsset?)
                    Image.asset(imageAsset, fit: BoxFit.cover),
                ColoredBox(
                  color: isDone
                      ? const Color(0xFFB3261E)
                      : timer.status == MeatTimerStatus.idle
                      ? const Color(0x33000000)
                      : const Color(0xB3000000),
                ),
                if (label != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: switch (timer.status) {
                              MeatTimerStatus.confirmStart ||
                              MeatTimerStatus.confirmCancel => const Color(
                                0xFFFFB45E,
                              ),
                              MeatTimerStatus.running => AppColors.textPrimary,
                              MeatTimerStatus.done => Colors.white,
                              MeatTimerStatus.idle => AppColors.textPrimary,
                            },
                            fontSize: timer.status == MeatTimerStatus.running
                                ? 34
                                : 22,
                            fontWeight: FontWeight.w700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 24, 12, 12),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xCC000000)],
                      ),
                    ),
                    child: Text(
                      config.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}

class _StationTimerTile extends ConsumerWidget {
  const _StationTimerTile({required this.timerId});

  final String timerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timer = ref.watch(
      stationTimersProvider.select((timers) => timers[timerId]!),
    );
    final label = switch (timer.status) {
      StationTimerStatus.ready => timer.name,
      StationTimerStatus.awaitingStart => 'Start?',
      StationTimerStatus.counting =>
        '00:${timer.remainingSeconds.toString().padLeft(2, '0')}',
      StationTimerStatus.awaitingCancel => 'Anulować?',
      StationTimerStatus.completed => 'Upłynął czas!',
    };
    final isAwaitingConfirmation =
        timer.status == StationTimerStatus.awaitingStart ||
        timer.status == StationTimerStatus.awaitingCancel;
    final isCounting =
        timer.status == StationTimerStatus.counting ||
        timer.status == StationTimerStatus.awaitingCancel;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => ref.read(stationTimersProvider.notifier).tap(timerId),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(
              color: isAwaitingConfirmation
                  ? const Color(0xFFFF9F43)
                  : AppColors.surfaceBorder,
              width: isAwaitingConfirmation ? 3 : 1,
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: switch (timer.status) {
                      StationTimerStatus.counting => AppColors.accentBright,
                      StationTimerStatus.awaitingStart ||
                      StationTimerStatus.awaitingCancel => const Color(
                        0xFFFFB45E,
                      ),
                      _ => AppColors.textPrimary,
                    },
                    fontSize: isCounting ? 30 : 22,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
