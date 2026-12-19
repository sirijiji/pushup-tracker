import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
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
    expect(find.text('of 50 push-ups'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(find.text('+10'), findsOneWidget);
  });

  testWidgets('tapping +1 and +10 updates the counter immediately', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PushUpTrackerApp(store: LogStore(prefs)));

    await tester.tap(find.text('+1'));
    await tester.pump();
    expect(counterText(tester), '1');
    expect(find.text('of 50 push-ups'), findsOneWidget);

    await tester.tap(find.text('+10'));
    await tester.pump();
    expect(counterText(tester), '11');
    expect(find.text('of 50 push-ups'), findsOneWidget);
  });

  testWidgets('home edits the goal in the hero and keeps reset low-emphasis', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(432, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final handle = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PushUpTrackerApp(store: LogStore(prefs)));

    expect(find.text('Daily Goal'), findsNothing);
    expect(find.bySemanticsLabel('Edit daily goal'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Reset today'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Reset today'));
    await tester.pumpAndSettle();
    expect(find.text('Reset today?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    handle.dispose();
  });

  testWidgets('home shortcuts expose tap actions to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PushUpTrackerApp(store: LogStore(prefs)));

    final data = tester.semantics
        .find(find.bySemanticsLabel('Presets'))
        .getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('a preset chosen now drives the next workout', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(PushUpTrackerApp(store: LogStore(prefs)));

    await tester.tap(find.text('Presets'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Endurance'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start workout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('Target: 20 reps x 5 sets'), findsOneWidget);
  });
}
