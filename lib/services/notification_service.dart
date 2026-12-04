import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Channel reserved for fry-station countdown reminders.
const String fryTimerChannelId = 'fry_timers';

/// Channel reserved for holding-cabinet expiry alerts.
const String holdingExpiryChannelId = 'holding_expiry';

/// Channel used for completed meat timers.
const String meatTimerChannelId = 'meat_timer_v2';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  ref.onDispose(service.dispose);
  return service;
});

/// Initializes local notifications and presents timer completion alerts.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialization;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  Future<void> initialize() {
    if (_initialized) return Future<void>.value();
    return _initialization ??= _initialize()
        .then((_) {
          _initialized = true;
        })
        .whenComplete(() {
          _initialization = null;
        });
  }

  Future<void> _initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
      macOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        await android?.createNotificationChannel(
          const AndroidNotificationChannel(
            meatTimerChannelId,
            'Timery mięsa — dźwięk alarmu',
            description: 'Powiadomienia o zakończonych timerach mięsa',
            importance: Importance.max,
            playSound: true,
            sound: RawResourceAndroidNotificationSound('alarm1'),
            enableVibration: true,
          ),
        );
        await android?.requestNotificationsPermission();
      case TargetPlatform.iOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      case TargetPlatform.macOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.windows:
        break;
    }
  }

  Future<void> showTimerCompleted(String timerName) async {
    await initialize();
    await _plugin.show(
      id: timerName.hashCode,
      title: 'Timer zakończony',
      body: 'Timer zakończony: $timerName!',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          meatTimerChannelId,
          'Timery mięsa — dźwięk alarmu',
          channelDescription: 'Powiadomienia o zakończonych timerach mięsa',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          sound: RawResourceAndroidNotificationSound('alarm1'),
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
        macOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
        ),
      ),
    );
  }

  void dispose() {}
}
