import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papaja/app.dart';

void main() {
  testWidgets('crew timers count down to completion', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crew'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery - Mięso'));
    await tester.pumpAndSettle();

    expect(find.text('Mięso 1'), findsOneWidget);
    expect(find.text('Mięso 5'), findsOneWidget);

    await tester.tap(find.text('Mięso 1'));
    await tester.pumpAndSettle();
    expect(find.text('Czy wystartować timer?'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(find.text('00:10'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Upłynął czas!'), findsOneWidget);
    expect(find.text('00:00'), findsNothing);
  });

  testWidgets('running timer can be cancelled and returned to ready', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crew'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery - Naklejki'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Naklejka 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Naklejka 1'));
    await tester.pumpAndSettle();

    expect(find.text('Anuluj timer'), findsWidgets);
    await tester.tap(find.text('Anuluj timer').last);
    await tester.pumpAndSettle();

    expect(find.text('Gotowy'), findsNWidgets(5));
    expect(find.text('00:08'), findsNothing);
  });
}
