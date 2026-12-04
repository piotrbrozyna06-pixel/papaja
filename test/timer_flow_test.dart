import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:papaja/app.dart';
import 'package:papaja/providers/timer_alarm_sound_provider.dart';
import 'package:papaja/services/notification_service.dart';
import 'package:papaja/services/timer_alarm_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('registered alarm sounds resolve to bundled assets', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final sounds = await container.read(timerAlarmSoundsProvider.future);

    expect(sounds.map((sound) => sound.id), contains('alarm1'));
    expect(sounds, isNotEmpty);
    for (final sound in sounds) {
      expect(sound.assetPath, matches(RegExp(r'^assets/audio/alarm\d+\.mp3$')));
      expect(rootBundle.load(sound.assetPath), completes);
    }
  });

  testWidgets('meat grid shows the four named product images', (tester) async {
    final notifications = _FakeNotificationService();
    await _openMeatTimers(tester, notifications);

    expect(find.text('Nuggets'), findsOneWidget);
    expect(find.byKey(const Key('meat-timer-nuggets')), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/nuggets.jpeg',
      ),
      findsOneWidget,
    );

    const timerLabels = {
      'nuggets': '3:45',
      'tenders': '3:15',
      'fillet': '6:00',
      'wings': '7:00',
    };
    for (final entry in timerLabels.entries) {
      final tile = find.byKey(Key('meat-timer-${entry.key}'));
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pump();
      await tester.tap(tile);
      await tester.pump();
      expect(find.text(entry.value), findsOneWidget);
    }

    await _showShortTimer(tester);
    expect(find.text('10 sekund'), findsOneWidget);
    expect(find.byKey(const Key('meat-timer-ten_seconds')), findsOneWidget);
  });

  testWidgets('10-second meat timer completes after ten seconds', (
    tester,
  ) async {
    final notifications = _FakeNotificationService();
    await _openMeatTimers(tester, notifications);
    await _showShortTimer(tester);
    final timer = find.byKey(const Key('meat-timer-ten_seconds'));

    await tester.tap(timer);
    await tester.pump();
    await tester.tap(timer);
    await tester.pump();
    expect(find.text('0:10'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));

    expect(find.text('Czas upłynął!'), findsOneWidget);
    expect(notifications.completedNames, ['10 sekund']);
  });

  testWidgets('meat timer settings save the selected sound', (tester) async {
    await _openMeatTimers(tester, _FakeNotificationService());

    await tester.tap(find.byKey(const Key('timer-settings-button')));
    await tester.pumpAndSettle();
    expect(find.text('Ustawienia Dzwonka'), findsOneWidget);
    expect(find.text('Dźwięk 1'), findsOneWidget);

    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('selected_timer_alarm_sound'), 'alarm1');
  });

  testWidgets('start confirmation expires and timer starts at full duration', (
    tester,
  ) async {
    await _openMeatTimers(tester, _FakeNotificationService());
    final nuggets = find.byKey(const Key('meat-timer-nuggets'));

    await tester.tap(nuggets);
    await tester.pump();
    expect(find.text('Start?'), findsOneWidget);

    await tester.pump(const Duration(seconds: 20));
    expect(find.text('Start?'), findsNothing);
    expect(find.text('Nuggets'), findsOneWidget);

    await tester.tap(nuggets);
    await tester.pump();
    await tester.tap(nuggets);
    await tester.pump();
    expect(find.text('3:45'), findsOneWidget);
  });

  testWidgets(
    'cancel confirmation keeps counting and confirmed cancel resets',
    (tester) async {
      await _openMeatTimers(tester, _FakeNotificationService());
      final nuggets = find.byKey(const Key('meat-timer-nuggets'));

      await _startNuggets(tester, nuggets);
      await tester.pump(const Duration(seconds: 2));
      await tester.tap(nuggets);
      await tester.pump();

      expect(find.text('Anulować?'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Anulować?'), findsOneWidget);

      await tester.tap(nuggets);
      await tester.pump();
      expect(find.text('Nuggets'), findsOneWidget);
      expect(find.text('3:40'), findsNothing);

      await tester.tap(nuggets);
      await tester.pump();
      await tester.tap(nuggets);
      await tester.pump();
      expect(find.text('3:45'), findsOneWidget);
    },
  );

  testWidgets('unconfirmed cancel returns to the live countdown', (
    tester,
  ) async {
    await _openMeatTimers(tester, _FakeNotificationService());
    final nuggets = find.byKey(const Key('meat-timer-nuggets'));

    await _startNuggets(tester, nuggets);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(nuggets);
    await tester.pump();
    await tester.pump(const Duration(seconds: 20));

    expect(find.text('Anulować?'), findsNothing);
    expect(find.text('3:23'), findsOneWidget);
  });

  testWidgets('completed timer turns red and sends a local notification', (
    tester,
  ) async {
    final notifications = _FakeNotificationService();
    await _openMeatTimers(tester, notifications);
    final nuggets = find.byKey(const Key('meat-timer-nuggets'));

    await _startNuggets(tester, nuggets);
    await tester.pump(const Duration(minutes: 3, seconds: 45));

    expect(find.text('Czas upłynął!'), findsOneWidget);
    expect(notifications.completedNames, ['Nuggets']);

    await tester.tap(nuggets);
    await tester.pump();
    expect(find.text('Czas upłynął!'), findsNothing);
    expect(find.text('Nuggets'), findsOneWidget);
  });

  testWidgets('completed timer alarms can be stopped independently', (
    tester,
  ) async {
    final notifications = _FakeNotificationService();
    final alarms = <String, _FakeTimerAlarm>{};
    await _openMeatTimers(tester, notifications, alarms: alarms);
    final nuggets = find.byKey(const Key('meat-timer-nuggets'));
    final tenders = find.byKey(const Key('meat-timer-tenders'));

    await _startNuggets(tester, nuggets);
    await _startNuggets(tester, tenders);
    await tester.pump(const Duration(minutes: 3, seconds: 15));
    await tester.pump(const Duration(seconds: 30));

    expect(alarms['nuggets']!.playCount, 1);
    expect(alarms['tenders']!.playCount, 1);
    expect(alarms['nuggets']!.playedAssets, ['assets/audio/alarm1.mp3']);
    expect(alarms['tenders']!.playedAssets, ['assets/audio/alarm1.mp3']);

    await tester.tap(nuggets);
    await tester.pump();

    expect(alarms['nuggets']!.stopCount, 1);
    expect(alarms['nuggets']!.isPlaying, isFalse);
    expect(alarms['tenders']!.stopCount, 0);
    expect(alarms['tenders']!.isPlaying, isTrue);
  });

  testWidgets('sticker timers retain their existing flow', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationServiceProvider.overrideWithValue(
            _FakeNotificationService(),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crew'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery - Naklejki'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Naklejka 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start?'));
    await tester.pumpAndSettle();
    expect(find.text('00:10'), findsOneWidget);
  });
}

Future<void> _openMeatTimers(
  WidgetTester tester,
  _FakeNotificationService notifications, {
  Map<String, _FakeTimerAlarm>? alarms,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        notificationServiceProvider.overrideWithValue(notifications),
        timerAlarmAudioFactoryProvider.overrideWithValue(
          (timerId) =>
              alarms?.putIfAbsent(timerId, _FakeTimerAlarm.new) ??
              _FakeTimerAlarm(),
        ),
      ],
      child: const MyApp(),
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.text('Crew'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Timery'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Timery - Mięso'));
  await tester.pumpAndSettle();
}

Future<void> _startNuggets(WidgetTester tester, Finder nuggets) async {
  await tester.tap(nuggets);
  await tester.pump();
  await tester.tap(nuggets);
  await tester.pump();
}

Future<void> _showShortTimer(WidgetTester tester) async {
  await tester.drag(find.byType(GridView), const Offset(0, -600));
  await tester.pumpAndSettle();
}

class _FakeNotificationService extends NotificationService {
  final List<String> completedNames = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> showTimerCompleted(String timerName) async {
    completedNames.add(timerName);
  }
}

class _FakeTimerAlarm implements TimerAlarmAudio {
  int playCount = 0;
  int stopCount = 0;
  bool isPlaying = false;
  final List<String> playedAssets = [];

  @override
  Future<void> playLoop(String assetPath) async {
    playCount++;
    playedAssets.add(assetPath);
    isPlaying = true;
  }

  @override
  Future<void> stop() async {
    stopCount++;
    isPlaying = false;
  }

  @override
  Future<void> dispose() async {
    isPlaying = false;
  }
}
