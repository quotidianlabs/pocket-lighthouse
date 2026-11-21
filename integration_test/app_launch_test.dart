import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:pocket_lighthouse/data/progress_repository.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:pocket_lighthouse/main.dart' as app;
import 'package:pocket_lighthouse/ui/game/game_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _repository = ProgressRepository(
  storageKey: 'pocket_lighthouse.integration_test',
);

Future<void> _launch(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [progressRepositoryProvider.overrideWithValue(_repository)],
      child: const app.PocketLighthouseApp(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _turn(WidgetTester tester, int row, int column) async {
  final lighthouse = find.bySemanticsLabel(
    RegExp('^Lighthouse at row $row, column $column,'),
  );
  await tester.ensureVisible(lighthouse);
  await tester.tap(lighthouse);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'The device saves the selected level, its turns, and completion',
    (tester) async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove(_repository.storageKey);
      addTearDown(() async {
        await preferences.remove(_repository.storageKey);
      });
      await _launch(tester);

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
        await _turn(tester, row, column);
      }

      expect(find.text('Puzzle solved!'), findsOneWidget);
      await _press(tester, 'Undo');
      expect(find.text('3 of 4 buoys matched'), findsOneWidget);
      await _press(tester, 'Reset');
      expect(find.text('2 of 4 buoys matched'), findsOneWidget);
      await _press(tester, 'Levels');
      await _press(tester, 'Breakwater');
      await _turn(tester, 4, 2);

      await tester.runAsync(() async {
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        do {
          await preferences.reload();
          final saved = await _repository.load();
          if (saved.selectedLevelId == 'breakwater' &&
              saved.selectedPuzzle.directions[(row: 3, column: 1)] ==
                  Direction.east &&
              saved.completedLevelIds.contains('first-light')) {
            return;
          }
          await Future<void>.delayed(const Duration(milliseconds: 50));
        } while (DateTime.now().isBefore(deadline));

        fail('The native preferences did not contain the latest progress.');
      });

      await tester.pumpWidget(const SizedBox.shrink());
      SharedPreferences.resetStatic();
      await _launch(tester);

      expect(find.text('Breakwater'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Lighthouse at row 4, column 2, facing east'),
        findsOneWidget,
      );
      await _press(tester, 'Levels');
      expect(find.text('1 of 12 completed'), findsOneWidget);
    },
  );
}
