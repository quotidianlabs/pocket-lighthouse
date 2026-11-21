import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pocket_lighthouse/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('First Light can be solved, undone, and reset on the device', (
    tester,
  ) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('First Light'), findsOneWidget);
    expect(find.text('2 of 4 buoys matched'), findsOneWidget);

    for (final (row, column) in const [
      (1, 2),
      (1, 2),
      (1, 2),
      (3, 4),
      (5, 2),
      (5, 2),
      (5, 2),
    ]) {
      await tester.tap(
        find.bySemanticsLabel(
          RegExp('^Lighthouse at row $row, column $column,'),
        ),
      );
      await tester.pumpAndSettle();
    }

    expect(find.text('Puzzle solved!'), findsOneWidget);

    final undo = find.text('Undo');
    await tester.ensureVisible(undo);
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(find.text('3 of 4 buoys matched'), findsOneWidget);

    final reset = find.text('Reset');
    await tester.ensureVisible(reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(find.text('2 of 4 buoys matched'), findsOneWidget);
  });
}
