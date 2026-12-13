import 'dart:async';

import 'package:flutter/material.dart'
    show
        Color,
        CustomPaint,
        ListView,
        Scrollable,
        Size,
        SizedBox,
        TextButton,
        Theme;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_lighthouse/data/levels.dart';
import 'package:pocket_lighthouse/data/progress_repository.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/main.dart' as app;
import 'package:pocket_lighthouse/ui/game/game_view_model.dart';
import 'package:pocket_lighthouse/ui/game/puzzle_board.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _turnLighthouse(WidgetTester tester, int row, int column) async {
  final lighthouse = find.bySemanticsLabel(
    RegExp('^Lighthouse at row $row, column $column,'),
  );
  await tester.ensureVisible(lighthouse);
  await tester.tap(lighthouse);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _launch(
  WidgetTester tester, {
  ProgressRepository? repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (repository != null)
          progressRepositoryProvider.overrideWithValue(repository),
      ],
      child: const app.PocketLighthouseApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _solveFirstLight(
  WidgetTester tester, {
  bool stopBeforeSolve = false,
}) async {
  for (final (row, column) in const [
    (1, 2),
    (1, 2),
    (1, 2),
    (3, 4),
    (5, 2),
    (5, 2),
    (5, 2),
  ].take(stopBeforeSolve ? 6 : 7)) {
    await _turnLighthouse(tester, row, column);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Tapping a lighthouse turns it and updates the buoys', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('Pocket Lighthouse'), findsOneWidget);
    expect(find.text('First Light'), findsOneWidget);
    expect(find.text('2 of 4 buoys matched'), findsOneWidget);

    await tester.tap(
      find.bySemanticsLabel('Lighthouse at row 3, column 4, facing north'),
    );
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel('Lighthouse at row 3, column 4, facing east'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Buoy at row 1, column 4, receives 0, needs 1'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Buoy at row 3, column 5, receives 1, needs 1'),
      findsOneWidget,
    );
  });

  testWidgets('A screen-reader tap turns the focused lighthouse', (
    tester,
  ) async {
    await _launch(tester);

    tester.semantics.tap(
      find.semantics.byLabel('Lighthouse at row 3, column 4, facing north'),
    );
    await tester.pumpAndSettle();

    expect(
      find.bySemanticsLabel('Lighthouse at row 3, column 4, facing east'),
      findsOneWidget,
    );
  });

  testWidgets(
    'Undo restores the last turn and Reset clears the board history',
    (tester) async {
      await _launch(tester);

      await _turnLighthouse(tester, 1, 2);
      await _turnLighthouse(tester, 3, 4);
      await _press(tester, 'Undo');

      expect(
        find.bySemanticsLabel('Lighthouse at row 1, column 2, facing west'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Lighthouse at row 3, column 4, facing north'),
        findsOneWidget,
      );

      await _press(tester, 'Reset');
      expect(
        find.bySemanticsLabel('Lighthouse at row 1, column 2, facing south'),
        findsOneWidget,
      );
      expect(find.text('2 of 4 buoys matched'), findsOneWidget);
    },
  );

  testWidgets('Solving First Light emphasizes Next until the solve is undone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _launch(tester);
    final next = find.widgetWithText(TextButton, 'Next');
    final title = find.text('First Light');
    final nextPosition = tester.getCenter(next) - tester.getTopLeft(title);

    await _solveFirstLight(tester);

    expect(find.text('Puzzle solved!'), findsOneWidget);
    expect(tester.getCenter(next) - tester.getTopLeft(title), nextPosition);
    expect(
      tester.widget<TextButton>(next).style?.backgroundColor?.resolve({}),
      Theme.of(tester.element(next)).colorScheme.primary,
    );

    await _press(tester, 'Undo');
    expect(find.text('Puzzle solved!'), findsNothing);
    expect(find.text('3 of 4 buoys matched'), findsOneWidget);
    expect(tester.widget<TextButton>(next).style, isNull);

    await _turnLighthouse(tester, 5, 2);
    await _press(tester, 'Next');
    expect(find.text('Breakwater'), findsOneWidget);
  });

  for (final (label, features, animated) in [
    ('motion enabled', const FakeAccessibilityFeatures(), true),
    (
      'Android animations disabled',
      const FakeAccessibilityFeatures(disableAnimations: true),
      false,
    ),
    (
      'iOS Reduce Motion',
      const FakeAccessibilityFeatures(reduceMotion: true),
      false,
    ),
  ]) {
    testWidgets('Solve feedback with $label keeps Next available', (
      tester,
    ) async {
      final dispatcher = tester.platformDispatcher;
      dispatcher.accessibilityFeaturesTestValue = features;
      addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
      await _launch(tester);
      await _solveFirstLight(tester, stopBeforeSolve: true);
      tester.semantics.tap(
        find.semantics.byLabel(RegExp(r'^Lighthouse at row 5, column 2,')),
      );
      await tester.pump();
      expect(find.text('Puzzle solved!'), findsOneWidget);
      final next = find.widgetWithText(TextButton, 'Next');
      expect(tester.widget<TextButton>(next).onPressed, isNotNull);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final boardPaint = find.descendant(
        of: find.byType(PuzzleBoard),
        matching: find.byType(CustomPaint),
      );
      final beam = paints;
      for (var index = 0; index < 9; index++) {
        beam.line();
      }
      beam.line(
        color: animated ? const Color(0xffffe6af) : const Color(0xa6ffce83),
      );
      expect(boardPaint.first, beam);

      final rim = paints..circle(color: const Color(0xff9be6d4));
      expect(boardPaint.first, animated ? rim : isNot(rim));

      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(find.text('Breakwater'), findsOneWidget);

      await _press(tester, 'Previous');
      expect(find.text('Puzzle solved!'), findsOneWidget);
      expect(boardPaint.first, isNot(rim));
    });
  }

  testWidgets('Enabling iOS Reduce Motion stops a running solve pulse', (
    tester,
  ) async {
    await _launch(tester);
    await _solveFirstLight(tester, stopBeforeSolve: true);
    tester.semantics.tap(
      find.semantics.byLabel(RegExp(r'^Lighthouse at row 5, column 2,')),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final boardPaint = find
        .descendant(
          of: find.byType(PuzzleBoard),
          matching: find.byType(CustomPaint),
        )
        .first;
    final rim = paints..circle(color: const Color(0xff9be6d4));
    expect(boardPaint, rim);

    final dispatcher = tester.platformDispatcher;
    dispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
      reduceMotion: true,
    );
    addTearDown(dispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pump();
    expect(boardPaint, isNot(rim));
    expect(find.text('Puzzle solved!'), findsOneWidget);
  });

  testWidgets('Previous and Next navigate in order and retain progress', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _launch(tester);

    final previous = find.widgetWithText(TextButton, 'Previous');
    final next = find.widgetWithText(TextButton, 'Next');
    expect(tester.widget<TextButton>(previous).onPressed, isNull);

    await _turnLighthouse(tester, 1, 2);
    await _press(tester, 'Next');
    expect(find.text('Breakwater'), findsOneWidget);
    await _press(tester, 'Previous');
    expect(
      find.bySemanticsLabel('Lighthouse at row 1, column 2, facing west'),
      findsOneWidget,
    );
    await _press(tester, 'Undo');
    expect(
      find.bySemanticsLabel('Lighthouse at row 1, column 2, facing south'),
      findsOneWidget,
    );

    for (final level in levels.skip(1)) {
      await _press(tester, 'Next');
      expect(find.text(level.name), findsOneWidget);
    }
    expect(tester.widget<TextButton>(next).onPressed, isNull);
    final lighthouse = find.bySemanticsLabel(
      'Lighthouse at row 1, column 2, facing east',
    );
    expect(tester.getSize(lighthouse).shortestSide, greaterThanOrEqualTo(48));

    await tester.pumpWidget(const SizedBox());
    SharedPreferences.resetStatic();
    await _launch(tester);
    expect(find.text('Last Light'), findsOneWidget);
    expect(tester.widget<TextButton>(next).onPressed, isNull);
  });

  testWidgets(
    'Level tips introduce the rules and the full guide stays available',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(320, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await _launch(tester);

      expect(find.textContaining('A buoy marked 0/1'), findsOneWidget);
      expect(find.textContaining('Cliffs stop beams.'), findsNothing);

      await _press(tester, 'Next');
      expect(find.textContaining('Cliffs stop beams.'), findsOneWidget);
      expect(find.textContaining('A buoy marked 0/1'), findsNothing);

      await _press(tester, 'Next');
      expect(find.textContaining('Cliffs stop beams.'), findsNothing);
      await _press(tester, 'Rules');
      expect(
        find.textContaining('buoys need two beams at once'),
        findsOneWidget,
      );
      await _press(tester, 'Done');
      expect(find.text('Rocky Cove'), findsOneWidget);

      for (var index = 0; index < 3; index++) {
        await _press(tester, 'Next');
      }
      expect(find.text('Crossing Lights'), findsOneWidget);
      expect(find.textContaining('A buoy marked 0/2'), findsOneWidget);
    },
  );

  testWidgets('Every level can be selected and solved on a narrow phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _launch(tester);
    const solutions = [
      'EEN',
      'EEN',
      'ESWN',
      'SENN',
      'SSNNN',
      'NSNWW',
      'EESWN',
      'SSENWE',
      'SENENW',
      'EESSEWN',
      'EESSWNE',
      'SEENWNWW',
    ];

    for (final (index, level) in levels.indexed) {
      await _press(tester, 'Levels');
      final list = find.byType(ListView);
      final choice = find.descendant(of: list, matching: find.text(level.name));
      await tester.scrollUntilVisible(
        choice,
        200,
        scrollable: find.descendant(
          of: list,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(choice);
      await tester.pumpAndSettle();
      await tester.tap(choice);
      await tester.pumpAndSettle();

      expect(find.text(level.name), findsOneWidget);
      expect(find.text('Puzzle solved!'), findsNothing);
      if (level.name == 'Last Light') {
        expect(
          find.bySemanticsLabel('Cliff at row 1, column 6'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('Buoy at row 7, column 4, receives 0, needs 2'),
          findsOneWidget,
        );
      }

      for (final (tower, entry) in level.startingDirections.entries.indexed) {
        final target = 'NESW'.indexOf(solutions[index][tower]);
        final turns = (target - entry.value.index) % Direction.values.length;
        for (var turn = 0; turn < turns; turn++) {
          await _turnLighthouse(
            tester,
            entry.key.row + 1,
            entry.key.column + 1,
          );
        }
      }
      expect(find.text('Puzzle solved!'), findsOneWidget, reason: level.name);
    }

    await _press(tester, 'Levels');
    expect(find.text('12 of 12 completed'), findsOneWidget);
  });

  testWidgets(
    'Reopening restores the selected board, turns, and earned completion',
    (tester) async {
      await _launch(tester);
      await _solveFirstLight(tester);
      await _press(tester, 'Reset');
      await _turnLighthouse(tester, 1, 2);
      await _press(tester, 'Levels');
      await _press(tester, 'Breakwater');
      await _turnLighthouse(tester, 4, 2);

      await tester.pumpWidget(const SizedBox());
      SharedPreferences.resetStatic();
      await _launch(tester);

      expect(find.text('Breakwater'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Lighthouse at row 4, column 2, facing east'),
        findsOneWidget,
      );

      await _press(tester, 'Reset');
      expect(
        find.bySemanticsLabel('Lighthouse at row 4, column 2, facing north'),
        findsOneWidget,
      );
      await _press(tester, 'Levels');
      expect(find.text('1 of 12 completed'), findsOneWidget);
      await _press(tester, 'First Light');
      expect(
        find.bySemanticsLabel('Lighthouse at row 1, column 2, facing west'),
        findsOneWidget,
      );
    },
  );

  testWidgets('Progress can be retried after a failed load or write', (
    tester,
  ) async {
    final preferences = _TestPreferences()..failRead = true;
    final repository = ProgressRepository(preferences: () async => preferences);
    await _launch(tester, repository: repository);

    expect(find.text('Progress couldn’t be loaded.'), findsOneWidget);
    preferences.failRead = false;
    await _press(tester, 'Retry');

    preferences.failWrite = true;
    await _turnLighthouse(tester, 1, 2);
    expect(find.text('Progress couldn’t be saved.'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Lighthouse at row 1, column 2, facing west'),
      findsOneWidget,
    );

    preferences.failWrite = false;
    await _press(tester, 'Retry save');
    expect(find.text('Progress couldn’t be saved.'), findsNothing);
    final saved = await repository.load();
    expect(
      saved.selectedPuzzle.directions[(row: 0, column: 1)],
      Direction.west,
    );
  });

  testWidgets('Rapid turns save the latest board in order', (tester) async {
    final release = Completer<void>();
    final preferences = _TestPreferences()..holdFirstWrite = release;
    final repository = ProgressRepository(preferences: () async => preferences);
    await _launch(tester, repository: repository);

    await _turnLighthouse(tester, 1, 2);
    await _turnLighthouse(tester, 1, 2);
    expect(preferences.writes, 1);

    release.complete();
    await tester.pumpAndSettle();

    expect(preferences.writes, 2);
    final saved = await repository.load();
    expect(
      saved.selectedPuzzle.directions[(row: 0, column: 1)],
      Direction.north,
    );
  });
}

class _TestPreferences implements SharedPreferences {
  bool failRead = false;
  bool failWrite = false;
  Completer<void>? holdFirstWrite;
  int writes = 0;
  String? value;

  @override
  Object? get(String key) {
    if (failRead) throw StateError('Read failed');
    return value;
  }

  @override
  Future<bool> setString(String key, String value) async {
    writes++;
    final hold = holdFirstWrite;
    holdFirstWrite = null;
    if (hold != null) await hold.future;
    if (failWrite) return false;
    this.value = value;
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
