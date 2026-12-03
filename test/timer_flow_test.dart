import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:papaja/app.dart';

void main() {
  testWidgets('crew timer uses in-tile confirmation and counts to completion', (
    tester,
  ) async {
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
    expect(find.text('Start?'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.tap(find.text('Start?'));
    await tester.pumpAndSettle();
    expect(find.text('00:10'), findsOneWidget);

    await tester.pump(const Duration(seconds: 10));
    expect(find.text('Upłynął czas!'), findsOneWidget);
    expect(find.text('00:00'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('running timer can be cancelled with a second tile tap', (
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
    await tester.tap(find.text('Start?'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('00:08'));
    await tester.pumpAndSettle();

    expect(find.text('Anulować?'), findsOneWidget);
    await tester.tap(find.text('Anulować?'));
    await tester.pumpAndSettle();

    expect(find.text('Naklejka 1'), findsOneWidget);
    expect(find.text('00:08'), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('unconfirmed cancellation returns to the running countdown', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crew'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Timery - Mięso'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mięso 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start?'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('00:08'));
    await tester.pumpAndSettle();
    expect(find.text('Anulować?'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('00:05'), findsOneWidget);
    expect(find.text('Anulować?'), findsNothing);
  });
}
