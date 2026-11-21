import 'package:flutter/rendering.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_lighthouse/main.dart' as app;

Future<void> _turnLighthouse(WidgetTester tester, int row, int column) async {
  await tester.tap(
    find.bySemanticsLabel(RegExp('^Lighthouse at row $row, column $column,')),
  );
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.text(label);
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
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
    app.main();
    await tester.pumpAndSettle();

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
      app.main();
      await tester.pumpAndSettle();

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

  testWidgets('Solving First Light shows a win on a narrow phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    app.main();
    await tester.pumpAndSettle();

    for (final (row, column) in const [
      (1, 2),
      (1, 2),
      (1, 2),
      (3, 4),
      (5, 2),
      (5, 2),
      (5, 2),
    ]) {
      await _turnLighthouse(tester, row, column);
    }

    expect(find.text('Puzzle solved!'), findsOneWidget);

    await _press(tester, 'Undo');
    expect(find.text('Puzzle solved!'), findsNothing);
    expect(find.text('3 of 4 buoys matched'), findsOneWidget);
  });
}
