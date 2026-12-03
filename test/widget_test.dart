import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:papaja/app.dart';
import 'package:papaja/services/notification_service.dart';

void main() {
  testWidgets('Role selection opens crew and manager dashboards', (
    tester,
  ) async {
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

    expect(find.text('Crew'), findsOneWidget);
    expect(find.text('Manager'), findsOneWidget);

    await tester.ensureVisible(find.text('Crew'));
    await tester.tap(find.text('Crew'));
    await tester.pumpAndSettle();

    expect(find.text('Zmywak i panierowanie'), findsNothing);
    expect(find.byTooltip('Wróć'), findsOneWidget);

    await tester.tap(find.byTooltip('Wróć'));
    await tester.pumpAndSettle();

    expect(find.text('Manager'), findsOneWidget);
    await tester.ensureVisible(find.text('Manager'));
    await tester.tap(find.text('Manager'));
    await tester.pumpAndSettle();

    expect(find.text('Prowadzenie zmiany'), findsNothing);
    expect(find.byTooltip('Wróć'), findsOneWidget);
  });
}

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> showTimerCompleted(String timerName) async {}
}
