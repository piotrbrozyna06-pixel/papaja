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
              itemCount: ids.length,
              itemBuilder: (context, index) =>
                  _StationTimerTile(timerId: ids[index]),
            ),
          ),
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
    final isCounting = timer.status == StationTimerStatus.counting ||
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
                      StationTimerStatus.awaitingCancel =>
                        const Color(0xFFFFB45E),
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
