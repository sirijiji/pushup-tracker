import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pushup_tracker/models/workout_session.dart';
import 'package:pushup_tracker/screens/counter_screen.dart';
import 'package:pushup_tracker/services/progression.dart';
import 'package:pushup_tracker/services/proximity_rep_counter.dart';

void main() {
  testWidgets('counter shows 0 and the target line on open', (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    final counter = FakeRepCounter();
    await tester.pumpWidget(
      MaterialApp(
        home: CounterScreen(
          counter: counter,
          initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
          onSessionComplete: (_, _) {},
        ),
      ),
    );
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('repTotal'))).data, '0');
    expect(find.textContaining('Target: 8 reps x 3 sets'), findsOneWidget);
    expect(find.text('Finish workout'), findsOneWidget);
  });

  testWidgets('emitted reps increment the live total and set counter', (
    tester,
  ) async {
    final counter = FakeRepCounter();
    await tester.pumpWidget(
      MaterialApp(
        home: CounterScreen(
          counter: counter,
          initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
          onSessionComplete: (_, _) {},
        ),
      ),
    );
    await tester.pump();

    counter.emitRep();
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('repTotal'))).data, '1');

    counter.emitRep();
    counter.emitRep();
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('repTotal'))).data, '3');
    expect(find.text('3 reps'), findsOneWidget);
  });

  testWidgets('undo decrements the total and set counter', (tester) async {
    final counter = FakeRepCounter();
    await tester.pumpWidget(
      MaterialApp(
        home: CounterScreen(
          counter: counter,
          initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
          onSessionComplete: (_, _) {},
        ),
      ),
    );
    await tester.pump();

    counter.emitRep();
    counter.emitRep();
    counter.emitRep();
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('repTotal'))).data, '3');

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('repTotal'))).data, '2');
  });

  testWidgets('End set records the set and resets the set counter', (
    tester,
  ) async {
    final counter = FakeRepCounter();
    await tester.pumpWidget(
      MaterialApp(
        home: CounterScreen(
          counter: counter,
          initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
          onSessionComplete: (_, _) {},
        ),
      ),
    );
    await tester.pump();

    counter.emitRep();
    counter.emitRep();
    counter.emitRep();
    counter.emitRep();
    await tester.pump();
    expect(find.text('4 reps'), findsOneWidget);

    await tester.tap(find.text('End set'));
    await tester.pump();
    expect(find.text('Rest time'), findsOneWidget);
    expect(find.text('Set 1'), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('repTotal'))).data, '4');
  });

  testWidgets('rep circle can be activated by assistive technology', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final counter = FakeRepCounter();
    await tester.pumpWidget(
      MaterialApp(
        home: CounterScreen(
          counter: counter,
          initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
          onSessionComplete: (_, _) {},
        ),
      ),
    );
    await tester.pump();

    final node = tester.semantics.find(
      find.bySemanticsLabel('0 reps recorded. Add one rep'),
    );
    final data = node.getSemanticsData();
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    expect(data.flagsCollection.isButton, isTrue);

    tester.semantics.tap(
      find.semantics.byLabel('0 reps recorded. Add one rep'),
    );
    await tester.pump();
    expect(tester.widget<Text>(find.byKey(const Key('repTotal'))).data, '1');
    handle.dispose();
  });

  testWidgets('counter lays out in landscape without overflow', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: CounterScreen(
          counter: FakeRepCounter(),
          initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
          onSessionComplete: (_, _) {},
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Finish workout'), findsOneWidget);
    expect(find.byKey(const Key('workoutArtwork')), findsNothing);
  });

  testWidgets(
    'portrait workout shows the push-up artwork with image semantics',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          home: CounterScreen(
            counter: FakeRepCounter(),
            initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
            onSessionComplete: (_, _) {},
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('workoutArtwork')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('workoutArtwork'))).height,
        96,
      );
      final artwork = tester.widget<Container>(
        find.byKey(const Key('workoutArtwork')),
      );
      expect(artwork.foregroundDecoration, isNull);
      final artworkImage = tester.widget<Image>(
        find.descendant(
          of: find.byKey(const Key('workoutArtwork')),
          matching: find.byType(Image),
        ),
      );
      expect(artworkImage.fit, BoxFit.contain);
      final node = tester.semantics.find(
        find.bySemanticsLabel('Illustration of an athlete doing a push-up'),
      );
      expect(node.getSemanticsData().flagsCollection.isImage, isTrue);
      expect(tester.takeException(), isNull);
      handle.dispose();
    },
  );

  testWidgets('tall small portrait shows artwork and keeps the rep total', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: const EdgeInsets.only(top: 24, bottom: 24)),
            child: CounterScreen(
              counter: FakeRepCounter(),
              initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
              onSessionComplete: (_, _) {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    // 360x800 viewport with system insets still has 752 px of usable height,
    // but the visibility threshold follows the full viewport height.
    expect(find.byKey(const Key('workoutArtwork')), findsOneWidget);
    expect(find.byKey(const Key('repTotal')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short portrait hides artwork to protect counter and controls', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: CounterScreen(
          counter: FakeRepCounter(),
          initialPlan: const ProgressivePlan(currentReps: 8, sets: 3),
          onSessionComplete: (_, _) {},
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('workoutArtwork')), findsNothing);
    expect(find.byKey(const Key('repTotal')), findsOneWidget);
    expect(find.text('Finish workout'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Done calls onSessionComplete with the session and pops', (
    tester,
  ) async {
    final counter = FakeRepCounter();
    WorkoutSession? capturedSession;
    ProgressivePlan? capturedPlan;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CounterScreen(
                      counter: counter,
                      initialPlan: const ProgressivePlan(
                        currentReps: 12,
                        sets: 3,
                        minReps: 8,
                        maxReps: 12,
                      ),
                      onSessionComplete: (session, newPlan) {
                        capturedSession = session;
                        capturedPlan = newPlan;
                      },
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(milliseconds: 500));

    // Two sets: 12 + 12, then End set twice and Done.
    for (var i = 0; i < 12; i++) {
      counter.emitRep();
    }
    await tester.pump();
    await tester.tap(find.text('End set'));
    await tester.pump();
    for (var i = 0; i < 12; i++) {
      counter.emitRep();
    }
    await tester.pump();
    await tester.tap(find.text('End set'));
    await tester.pump();

    await tester.tap(find.text('Finish workout'));
    await tester.pump(const Duration(milliseconds: 500));

    expect(capturedSession, isNotNull);
    expect(capturedSession!.setReps, [12, 12]);
    expect(capturedSession!.totalReps, 24);
    // All sets hit the top (12): plan bumps to 13.
    expect(capturedPlan!.currentReps, 13);
    // Pushed the route: back on the 'open' screen.
    expect(find.text('open'), findsOneWidget);
  });
}
