import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:papaja/core/theme/app_colors.dart';
import 'package:papaja/core/theme/theme.dart';
import 'package:papaja/providers/timer_provider.dart';
import 'package:papaja/widgets/ambient_background.dart';
import 'package:papaja/widgets/assistant_app_bar.dart';

enum TimerGroup { meat, stickers }

class TimerListScreen extends StatelessWidget {
  const TimerListScreen({super.key, required this.group});

  final TimerGroup group;

  @override
  Widget build(BuildContext context) {
    final isMeat = group == TimerGroup.meat;
    final ids = List.generate(
      5,
      (index) => '${isMeat ? 'meat' : 'sticker'}_${index + 1}',
    );

    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AssistantAppBar(
          title: isMeat ? 'Timery - Mięso' : 'Timery - Naklejki',
          onBack: () => context.pop(),
        ),
        body: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          itemCount: ids.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _StationTimerTile(timerId: ids[index]),
        ),
      ),
    );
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _handleTap(context, ref, timer),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.iconWell,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(color: AppColors.borderBright),
                  ),
                  child: const Icon(
                    Icons.timer_outlined,
                    color: AppColors.accentBright,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timer.name,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _statusLabel(timer),
                        style: TextStyle(
                          color: timer.status == StationTimerStatus.completed
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize: 14,
                          fontWeight:
                              timer.status == StationTimerStatus.completed
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                if (timer.status == StationTimerStatus.counting)
                  Text(
                    '00:${timer.remainingSeconds.toString().padLeft(2, '0')}',
                    style: const TextStyle(
                      color: AppColors.accentBright,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  )
                else
                  Icon(
                    timer.status == StationTimerStatus.completed
                        ? Icons.check_circle_outline_rounded
                        : Icons.play_circle_outline_rounded,
                    color: AppColors.accentBright,
                    size: 28,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _statusLabel(StationTimer timer) {
    return switch (timer.status) {
      StationTimerStatus.ready => 'Gotowy',
      StationTimerStatus.counting => 'Odlicza',
      StationTimerStatus.completed => 'Upłynął czas!',
    };
  }

  Future<void> _handleTap(
    BuildContext context,
    WidgetRef ref,
    StationTimer timer,
  ) async {
    if (timer.status == StationTimerStatus.completed) return;

    final isRunning = timer.status == StationTimerStatus.counting;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isRunning ? 'Anuluj timer' : 'Czy wystartować timer?'),
        content: Text(
          isRunning
              ? 'Czy na pewno anulować timer ${timer.name}?'
              : 'Timer ${timer.name} będzie odliczał 10 sekund.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Wróć'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(isRunning ? 'Anuluj timer' : 'Start'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (isRunning) {
      ref.read(stationTimersProvider.notifier).cancel(timer.id);
    } else {
      ref.read(stationTimersProvider.notifier).start(timer.id);
    }
  }
}
