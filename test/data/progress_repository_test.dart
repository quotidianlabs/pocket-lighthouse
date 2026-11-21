import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_lighthouse/data/progress_repository.dart';
import 'package:pocket_lighthouse/domain/level.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const repository = ProgressRepository();

  test('A malformed local save opens a fresh campaign', () async {
    SharedPreferences.setMockInitialValues({repository.storageKey: '{invalid'});

    final progress = await repository.load();

    expect(progress.selectedLevelId, 'first-light');
    expect(progress.completedLevelIds, isEmpty);
    expect(progress.puzzles, hasLength(12));
  });

  test(
    'An invalid saved board leaves other boards and completions intact',
    () async {
      SharedPreferences.setMockInitialValues({
        repository.storageKey: jsonEncode({
          'version': 1,
          'selectedLevelId': 'retired-level',
          'completedLevelIds': ['first-light', 'retired-level', 1],
          'puzzles': {
            'first-light': {'0,1': 'west', '2,3': 'north', '4,1': 'east'},
            'breakwater': {'2,0': 'east', '3,1': 'invalid', '4,3': 'west'},
            'rocky-cove': {'0,1': 'north'},
          },
        }),
      });

      final progress = await repository.load();

      expect(progress.selectedLevelId, 'first-light');
      expect(
        progress.selectedPuzzle.directions[(row: 0, column: 1)],
        Direction.west,
      );
      expect(progress.completedLevelIds, {'first-light'});
      for (final id in ['breakwater', 'rocky-cove']) {
        final puzzle = progress.puzzles[id]!;
        expect(puzzle.directions, puzzle.level.startingDirections);
      }
    },
  );
}
