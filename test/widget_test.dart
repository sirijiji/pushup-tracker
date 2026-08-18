import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pushup_tracker/main.dart';
import 'package:pushup_tracker/services/log_store.dart';

String counterText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('todayCount'))).data!;

void main() {
  testWidgets('today counter starts at 0 with the default goal visible', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PushUpTrackerApp(store: LogStore(prefs)));

    expect(counterText(tester), '0');
    expect(find.text('0 / 50'), findsOneWidget);
    expect(find.text('+1 push-up'), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
  });

  testWidgets('tapping +1 and +10 updates the counter immediately', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PushUpTrackerApp(store: LogStore(prefs)));

    await tester.tap(find.text('+1 push-up'));
    await tester.pump();
    expect(counterText(tester), '1');
    expect(find.text('1 / 50'), findsOneWidget);

    await tester.tap(find.text('+10'));
    await tester.pump();
    expect(counterText(tester), '11');
    expect(find.text('11 / 50'), findsOneWidget);
  });
}
